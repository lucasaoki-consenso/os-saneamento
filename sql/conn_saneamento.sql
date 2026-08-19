SELECT *
FROM fato_os_saneamento
WHERE 'Todos' IN (${p_municipio}) OR MUNICIPIO IN (${p_municipio})
	AND DATA_ABERTURA >= ${p_data_inicio}
	AND DATA_ABERTURA <= ${p_data_fim}
ORDER BY MUNICIPIO, DATA_ABERTURA DESC