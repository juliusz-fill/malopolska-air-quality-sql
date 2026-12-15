-- 1. Main view

CREATE OR REPLACE VIEW v_pomiary_dzienne AS
SELECT 
    pd.data,
    m.nazwa AS miasto,
    s.nazwa AS stacja,
    pd.pm10
FROM pomiary_dobowe pd
JOIN stacje s ON pd.kod_stacji = s.kod
JOIN miasta m ON s.miasto_id = m.id;

-- 2. City ranking

SELECT 
    miasto,
    COUNT(*) AS liczba_pomiarow,
    ROUND(AVG(pm10), 2) AS srednie_pm10,
    MAX(pm10) AS max_pm10,
    SUM(CASE WHEN pm10 > 50 THEN 1 ELSE 0 END) AS dni_powyzej_normy,
    ROUND(100.0 * SUM(CASE WHEN pm10 > 50 THEN 1 ELSE 0 END) / COUNT(*), 1) AS procent_przekroczen
FROM v_pomiary_dzienne
GROUP BY miasto
ORDER BY srednie_pm10 DESC;

-- 3. Anti-smog ban impact

SELECT 
    m.nazwa AS miasto,
    m.data_zakazu,
    CASE WHEN pd.data < m.data_zakazu THEN 'Przed zakazem' ELSE 'Po zakazie' END AS okres,
    ROUND(AVG(pd.pm10), 2) AS srednie_pm10,
    ROUND(100.0 * SUM(CASE WHEN pd.pm10 > 50 THEN 1 ELSE 0 END) / COUNT(*), 1) AS procent_przekroczen
FROM pomiary_dobowe pd
JOIN stacje s ON pd.kod_stacji = s.kod
JOIN miasta m ON s.miasto_id = m.id
WHERE m.data_zakazu IS NOT NULL
GROUP BY m.nazwa, m.data_zakazu, okres
ORDER BY m.nazwa, okres;

-- 4. Weather and weekend impact

SELECT 
    CASE 
        WHEN pog.temp_sr < 0 THEN '1. Mróz (< 0°C)'
        WHEN pog.temp_sr BETWEEN 0 AND 10 THEN '2. Chłodno (0-10°C)'
        WHEN pog.temp_sr > 10 AND pog.temp_sr <= 20 THEN '3. Umiarkowanie (10-20°C)'
        ELSE '4. Ciepło (> 20°C)'
    END AS przedzial_temp,
    k.dzien_wolny,
    COUNT(*) AS liczba_obserwacji,
    ROUND(AVG(pd.pm10), 2) AS srednie_pm10
FROM pomiary_dobowe pd
JOIN stacje s ON pd.kod_stacji = s.kod
JOIN miasta m ON s.miasto_id = m.id
JOIN pogoda_dobowa pog ON m.stacja_meteo = pog.stacja_meteo AND pd.data = pog.data
JOIN kalendarz k ON pd.data = k.data
GROUP BY przedzial_temp, k.dzien_wolny
ORDER BY przedzial_temp, k.dzien_wolny;
