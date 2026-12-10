library(statmod)
library(tweedie)


train = read.csv("261A_P2/training.csv")
test = read.csv("261A_P2/testing.csv")

model_equation = PurePremium ~ DrivAge +
	# Region +
	VehPower +
	VehAge +
	# VehBrand +
	VehGas +
	BonusMalus +
	Density

profile_fit = tweedie_profile(
	model_equation,
	weights = Exposure,
	data = train,
	# p.vec = seq(1.1, 1.9, by = 0.1),
	p.vec = c(1.4, 1.5, 1.6),
	link.power = 0,
	do.plot = TRUE
)

best_p = profile_fit$p.max
dispersion = profile_fit$phi.max
# best_p = 1.5

tmodel = glm(
	model_equation,
	weights = Exposure,
	data = train,
	family = tweedie(var.power = best_p, link.power = 0)
)

lmodel = lm(
	model_equation,
	weights = Exposure,
	data = train
)

summary(tmodel)
summary(lmodel)

saveRDS(tmodel, "261A_P2/models/tmodel.rds")
saveRDS(lmodel, "261A_P2/models/lmodel.rds")

tpreds = predict(tmodel, test, type = "response")
test$PurePremiumTweedie = tpreds

lambda = test$Exposure * tweedie_lambda(tpreds, dispersion, best_p)

lpreds = predict(lmodel, test, type = "response")
# lpreds[lpreds < 0] = 0
test$PurePremiumMLR = lpreds


# poisson p(x = 0)
test$`P(NoClaims)` = exp(-lambda)

tdev = family(tmodel)$dev.resids(
	y = test$PurePremium,
	mu = tpreds,
	wt = test$Exposure
)

ldev = family(lmodel)$dev.resids(
	y = test$PurePremium,
	mu = lpreds,
	wt = test$Exposure
)

tewd = sum(tdev) / sum(test$Exposure)
cat("Tweedie Exposure Weighted Deviance: ", tewd, "\n")

lewd = sum(ldev) / sum(test$Exposure)
cat("MLR Exposure Weighted Deviance: ", lewd, "\n")

c(
	predicted = mean(test$`P(NoClaims)`),
	observed = mean(test$PurePremium == 0)
)

write.csv(test, "261A_P2/preds.csv", row.names = FALSE)



