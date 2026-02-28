-- Is there any association between a particular type of opioid and number of overdose deaths?
-- 1. drug name - drug & prescription
-- 2. opioid flag - drug
-- 3. overdose deaths - overdose_deaths
-- 4. fipscounty - overdose_deaths and zip_fips
-- 5. zip - zipfips & prescriber


-- SELECT SUM(overdose_deaths) 
-- FROM overdose_deaths
-- --LIMIT 1;

-- SELECT DISTINCT drug_name
-- FROM drug
-- WHERE opioid_drug_flag = 'Y'

WITH opioid_type AS(
	SELECT DISTINCT d.drug_name,
		--d.generic_name,
		prescriber.nppes_provider_state AS states,
		z.fipscounty
	FROM drug d
LEFT JOIN prescription p
ON p.drug_name = d.drug_name
LEFT JOIN prescriber 
ON prescriber.npi = p.npi
LEFT JOIN zip_fips z
ON z.zip = prescriber.nppes_provider_zip5
--LEFT JOIN fips_county f
--ON f.fipscounty::INT = z.fipscounty::INT
WHERE d.	opioid_drug_flag = 'Y'
AND prescriber.nppes_provider_state = 'TN'
AND z.fipscounty IS NOT NULL
--AND f.fipscounty IS NOT NULL
--GROUP BY d.drug_name,
	--d.generic_name,
	--z.fipscounty,
--	prescriber.nppes_provider_state
),
odd AS (
	SELECT opioid_type.drug_name,
		--opioid_type.generic_name,
		SUM(o.overdose_deaths) AS total_overdose_deaths
FROM opioid_type
--LEFT JOIN fips_county f
--ON f.fipscounty::INT = opioid_type.fipscounty::INT
--AND f.state = opioid_type.states
INNER JOIN overdose_deaths o
ON o.fipscounty::INT = opioid_type.fipscounty::INT
GROUP BY opioid_type.drug_name
	--opioid_type.generic_name
)
SELECT * 
FROM odd
WHERE total_overdose_deaths IS NOT NULL
--AND drug_name = 'MORPHINE SULFATE ER'
ORDER BY total_overdose_deaths DESC;
