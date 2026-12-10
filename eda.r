


train = read.csv("261A_P2/training.csv")
train = train[train$PurePremium < 50000, ]
pp = train$PurePremium

par(mfrow = c(1, 1))
summary(train$Density)
hist(train$Density)


summary(train$DrivAge)
hist(train$DrivAge)

plot(train$BonusMalus, pp)
plot(log(train$BonusMalus), pp)
plot(log(log(train$BonusMalus)), pp)

plot(train$Density, pp)
plot(log(train$Density), pp)
# hist(train$PurePremium)

q = 50000
cat(q, " Percentile of TotalClaims: ", ecdf(train$TotalClaims)(q))