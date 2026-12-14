## Pure Premium Regression with a Tweedie GLM

In this project, I compare a Tweedie GLM to an MLR model using the same covariates as predictors, to predict the pure premium a group of insurance customers have.

Overall, the MLR model predicts closer averages to the true pure premium that the customers had as compared to the true pure premium. However, the MLR model had a major downfall where it predicted negative values of pure premium which are impossible. Also, because the tweedie distribution is a combination of Poisson and Gamma, we can determine the probability that a customer will have a claim in the first place. The tweedie GLM is within 0.05 of the true groupwise probability of pure premiums, showing that it correctly models the customer's accident rates.

## Data

The data comes from the French Third Party Motorist Dataset, and can be found [here](https://huggingface.co/datasets/mabilton/fremtpl2). There is no license I could find for it.

## AI Acknowledgement

For this project, I used AI to create figures, and learn/understand some of the GLM content from *Generalized Linear Models for Insurance Rating*. 