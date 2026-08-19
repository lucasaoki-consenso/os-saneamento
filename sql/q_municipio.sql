SELECT 'Todos' AS municipio
UNION
SELECT DISTINCT municipio
FROM fato_os_saneamento
ORDER BY municipio