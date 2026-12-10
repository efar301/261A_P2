library(ggplot2)
library(ggpubr)

pred = read.csv("261A_P2/preds.csv", check.names = FALSE)

tmodel = readRDS("261A_P2/models/tmodel.rds")
lmodel = readRDS("261A_P2/models/lmodel.rds")

get_errors = function(filter, group_name) {
	group = pred[which(filter), ]
	percent_group_exposure = sum(group$Exposure) / sum(pred$Exposure)
	pred_pp_t = sum(
		(group$PurePremiumTweedie * group$Exposure) / sum(group$Exposure)
	)
	pred_pp_mlr = sum(
		(group$PurePremiumMLR * group$Exposure) / sum(group$Exposure)
	)
	true_pp = sum((group$PurePremium * group$Exposure) / sum(group$Exposure))
	print("\n")
	cat("        True Pure Premium for", group_name, ": ", true_pp, "\n")
	cat("Tweedie Pred Pure Premium for", group_name, ": ", pred_pp_t, "\n")
	cat("    MLR Pred Pure Premium for", group_name, ": ", pred_pp_mlr, "\n")
	cat("Tweedie OP Ratio: ", true_pp / pred_pp_t)
	cat("    MLR OP Ratio: ", true_pp / pred_pp_mlr, "\n")
	cat("Total Exposure:", percent_group_exposure)
	print("\n")
}

get_probs = function(filter, group_name) {
	group = pred[which(filter), ]
	predicted_prob = mean(group$`P(NoClaims)`)
	observed_prob = mean(group$ClaimNb == 0)
	cat("\n", group_name, "\n", sep = "")
	cat("Pred P(NoClaims) =", predicted_prob, "\n")
	cat("True P(NoClaims) =", observed_prob, "\n")
}

plot_change = function(subject, var, var_range) {
	person = pred[pred$IDpol == subject, ]
	model = readRDS("261A_P2/models/tmodel.rds")

	out = c()
	for (i in var_range) {
		person[[var]] = i
		prediction = predict(model, person, type = "response")
		out = append(out, prediction)
	}

	plot_data = data.frame(value = var_range, prediction = out)

	if (is.character(var_range)) {
		plot_data$value = factor(plot_data$value, levels = var_range)
	}

	p = ggplot(plot_data, aes(x = value, y = prediction, group = 1)) +
		geom_line(col = "red") +
		labs(
			title = paste(
				"Predicted Pure Premium vs Change in",
				var,
				paste0("[", subject, "]")
			),
			x = var,
			y = "Predicted Pure Premium"
		) +
		theme_minimal() +
		theme(axis.text.x = element_text(angle = 45, hjust = 1, ))

	if (is.character(var_range)) {
		p = p + geom_point(col = "red")
	}

	print(p)
}

young = pred$AgeGroup == "18-25"
middle = pred$AgeGroup == "26-40"
old = pred$AgeGroup == "41-65"
senior = pred$AgeGroup == "66-81"

young_rural = pred$AgeGroup == "18-25" & pred$DensityGroup == "Low"
young_urban = pred$AgeGroup == "18-25" & pred$DensityGroup == "High"
old_rural = pred$AgeGroup == "41-65" & pred$DensityGroup == "Low"
old_urban = pred$AgeGroup == "41-65" & pred$DensityGroup == "High"

gas = pred$VehGas == "Regular"
diesel = pred$VehGas == "Diesel"

good = pred$BonusMalus < 100
average = pred$BonusMalus >= 100 & pred$BonusMalus < 150
poor = pred$BonusMalus >= 150

old_good = pred$BonusMalus < 100 & pred$AgeGroup == "41-65"
old_average = pred$BonusMalus >= 100 &
	pred$BonusMalus < 150 &
	pred$AgeGroup == "41-65"
old_poor = pred$BonusMalus >= 150 & pred$AgeGroup == "41-65"


low_density = pred$DensityGroup == "Low"
medium_density = pred$DensityGroup == "Medium"
high_density = pred$DensityGroup == "High"

get_errors(young, "18-25")
get_errors(middle, "26-40")
get_errors(old, "41-65")
get_errors(senior, "66-81")

get_errors(young_rural, "18-25, Rural")
get_errors(young_urban, "18-25, Urban")
get_errors(old_rural, "41-65, Rural")
get_errors(old_urban, "41-65, Urban")

get_errors(gas, "Gas Vehicles")
get_errors(diesel, "Diesel Vehicles")

get_errors(good, "Good Drivers")
get_errors(average, "Average Drivers")
get_errors(poor, "Poor Drivers")

get_errors(low_density, "Low Density")
get_errors(medium_density, "Medium Density")
get_errors(high_density, "High Density")

get_errors(rep(TRUE, nrow(pred)), "All policies")

get_probs(young, "18-25")
get_probs(middle, "26-40")
get_probs(old, "41-65")
get_probs(senior, "66-81")

get_probs(young_rural, "18-25, Rural")
get_probs(young_urban, "18-25, Urban")
get_probs(old_rural, "41-65, Rural")
get_probs(old_urban, "41-65, Urban")

get_probs(gas, "Gas Vehicles")
get_probs(diesel, "Diesel Vehicles")

get_probs(good, "Good Drivers")
get_probs(average, "Average Drivers")
get_probs(poor, "Poor Drivers")

get_probs(low_density, "Low Density")
get_probs(medium_density, "Medium Density")
get_probs(high_density, "High Density")

get_probs(rep(TRUE, nrow(pred)), "All policies")

# policy = 62898
policy = 2117037
plot_change(policy, "DrivAge", 18:100)
plot_change(policy, "VehAge", 0:100)
plot_change(policy, "VehPower", 4:15)
plot_change(policy, "BonusMalus", 50:230)
plot_change(policy, "VehGas", c("Regular", "Diesel"))
# plot_change(policy, "Region", c("Aquitaine", "Pays-de-la-Loire", "Provence-Alpes-Cotes-D'Azur", "Ile-de-France", "Corse", "Languedoc-Roussillon", "Poitou-Charentes", "Bourgogne", "Picardie", "Midi-Pyrenees", "Basse-Normandie", "Champagne-Ardenne", "Nord-Pas-de-Calais"))
# plot_change(policy, "Area", c("A", "B", "C", "D", "E", "F"))
