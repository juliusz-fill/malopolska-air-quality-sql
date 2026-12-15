SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for kalendarz
-- ----------------------------
DROP TABLE IF EXISTS `kalendarz`;
CREATE TABLE `kalendarz` (
  `data` date NOT NULL,
  `rok` smallint(6) NOT NULL,
  `miesiac` tinyint(4) NOT NULL,
  `dzien_tyg` tinyint(4) NOT NULL,
  `nazwa_dnia` varchar(15) NOT NULL,
  `weekend` tinyint(1) NOT NULL,
  `swieto` varchar(40) DEFAULT NULL,
  `dzien_wolny` tinyint(1) NOT NULL,
  PRIMARY KEY (`data`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- ----------------------------
-- Table structure for miasta
-- ----------------------------
DROP TABLE IF EXISTS `miasta`;
CREATE TABLE `miasta`  (
  `id` int(11) NOT NULL,
  `nazwa` varchar(60) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `data_zakazu` date NULL DEFAULT NULL,
  `stacja_meteo` char(9) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `nazwa`(`nazwa` ASC) USING BTREE,
  INDEX `fk_miasta_meteo`(`stacja_meteo` ASC) USING BTREE,
  CONSTRAINT `fk_miasta_meteo` FOREIGN KEY (`stacja_meteo`) REFERENCES `stacje_meteo` (`kod`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = Dynamic;

-- Table structure for pogoda_dobowa
-- ----------------------------
DROP TABLE IF EXISTS `pogoda_dobowa`;
CREATE TABLE `pogoda_dobowa`  (
  `stacja_meteo` char(9) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `data` date NOT NULL,
  `temp_sr` decimal(4, 1) NULL DEFAULT NULL,
  `temp_min` decimal(4, 1) NULL DEFAULT NULL,
  `temp_max` decimal(4, 1) NULL DEFAULT NULL,
  `opad` decimal(5, 1) NULL DEFAULT NULL,
  `wiatr` decimal(4, 1) NULL DEFAULT NULL,
  `wilgotnosc` decimal(4, 1) NULL DEFAULT NULL,
  PRIMARY KEY (`stacja_meteo`, `data`) USING BTREE,
  INDEX `fk_pogoda_kalendarz`(`data` ASC) USING BTREE,
  CONSTRAINT `fk_pogoda_kalendarz` FOREIGN KEY (`data`) REFERENCES `kalendarz` (`data`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_pogoda_meteo` FOREIGN KEY (`stacja_meteo`) REFERENCES `stacje_meteo` (`kod`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for pomiary_dobowe
-- ----------------------------
DROP TABLE IF EXISTS `pomiary_dobowe`;
CREATE TABLE `pomiary_dobowe`  (
  `kod_stacji` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `data` date NOT NULL,
  `pm10` decimal(9, 5) NOT NULL,
  PRIMARY KEY (`kod_stacji`, `data`) USING BTREE,
  INDEX `ix_data`(`data` ASC) USING BTREE,
  CONSTRAINT `fk_pomiary_kalendarz` FOREIGN KEY (`data`) REFERENCES `kalendarz` (`data`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_pomiary_stacje` FOREIGN KEY (`kod_stacji`) REFERENCES `stacje` (`kod`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for stacje
-- ----------------------------
DROP TABLE IF EXISTS `stacje`;
CREATE TABLE `stacje`  (
  `kod` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `kod_miedzynarodowy` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `nazwa` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `miasto_id` int(11) NOT NULL,
  `stary_kod` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `typ_stacji` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `typ_obszaru` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `rodzaj_stacji` varchar(40) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `data_uruchomienia` date NULL DEFAULT NULL,
  `data_zamkniecia` date NULL DEFAULT NULL,
  `szerokosc` decimal(9, 6) NULL DEFAULT NULL,
  `dlugosc` decimal(9, 6) NULL DEFAULT NULL,
  PRIMARY KEY (`kod`) USING BTREE,
  INDEX `fk_stacje_miasta`(`miasto_id` ASC) USING BTREE,
  CONSTRAINT `fk_stacje_miasta` FOREIGN KEY (`miasto_id`) REFERENCES `miasta` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for stacje_meteo
-- ----------------------------
DROP TABLE IF EXISTS `stacje_meteo`;
CREATE TABLE `stacje_meteo`  (
  `kod` char(9) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `nazwa` varchar(40) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  PRIMARY KEY (`kod`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- View structure for v_pomiary_dzienne
-- ----------------------------
DROP VIEW IF EXISTS `v_pomiary_dzienne`;
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER VIEW `v_pomiary_dzienne` AS select `pd`.`data` AS `data`,`m`.`nazwa` AS `miasto`,`s`.`nazwa` AS `stacja`,`pd`.`pm10` AS `pm10` from ((`pomiary_dobowe` `pd` join `stacje` `s` on(`pd`.`kod_stacji` = `s`.`kod`)) join `miasta` `m` on(`s`.`miasto_id` = `m`.`id`));

-- ----------------------------
-- View structure for v_stacje
-- ----------------------------
DROP VIEW IF EXISTS `v_stacje`;
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER VIEW `v_stacje` AS select `s`.`kod` AS `kod`,`s`.`nazwa` AS `stacja`,`m`.`nazwa` AS `miasto`,`s`.`typ_stacji` AS `typ_stacji`,concat(`s`.`szerokosc`,',',`s`.`dlugosc`) AS `wspolrzedne` from (`stacje` `s` join `miasta` `m` on(`s`.`miasto_id` = `m`.`id`));

SET FOREIGN_KEY_CHECKS = 1;
