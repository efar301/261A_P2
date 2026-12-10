library(CASdatasets)
library(rsample)
library(tidyr)
library(dplyr)

data(freMTPL2freq)
data(freMTPL2sev)

set.seed(67)

dupes = freMTPL2freq %>%
    group_by(across(everything())) %>%
    filter(n() > 1) %>%
    ungroup()

agg_claims = freMTPL2sev %>%
	mutate(
		IDpol = as.integer(as.character(IDpol)),
		ClaimAmount = pmin(ClaimAmount, 100000)
		# ClaimAmount = pmin(ClaimAmount, 75000)
	) %>%
	summarize(TotalClaims = sum(ClaimAmount), .by = IDpol)

expanded = freMTPL2freq %>%
	mutate(
		IDpol = as.integer(as.character(IDpol)),
		ClaimFreq = ClaimNb / Exposure,
		Power = as.integer(VehPower)
	) %>%
	mutate(
		AgeGroup = case_when(
			DrivAge >= 18 & DrivAge < 26 ~ "18-25",
			DrivAge >= 26 & DrivAge < 41 ~ "26-40",
			DrivAge >= 41 & DrivAge < 66 ~ "41-65",
			DrivAge >= 66 & DrivAge < 81 ~ "66-81",
			DrivAge >= 81 & DrivAge <= 100 ~ "81-100"
		)
	) %>%
	mutate(
		DensityGroup = case_when(
			Density < 1000 ~ "Low",
			Density >= 1000 & Density < 5000 ~ "Medium",
			Density >= 5000 ~ "High"
		)
	) %>%
	left_join(agg_claims, by = "IDpol") %>%
	replace_na(list(TotalClaims = 0)) %>%
	mutate(
		PurePremium = TotalClaims / Exposure
	) %>%
	replace_na(list(PurePremium = 0))


data_split = initial_split(expanded, prop = .80)

training = training(data_split)
testing = testing(data_split)

write.csv(training, "261A_P2/training.csv", row.names = FALSE)
write.csv(testing, "261A_P2/testing.csv", row.names = FALSE)
