

##################################### Part B ######################################

# Load necessary libraries
library(dplyr)        # for data manipulation
library(ggplot2)      # for visualizations (optional later)
library(specr)        # for specification curve analysis


# Read the dataset
data <- read.csv("anxiety_depression_data.csv")

# Replace "None" with NA so we can handle missing values properly
data[data == "None"] <- NA

# Remove rows with missing values 
data <- na.omit(data)


# Shorten variable names to make code cleaner
data <- data %>%
  rename(
    sleep = Sleep_Hours,
    activity = Physical_Activity_Hrs,
    support = Social_Support_Score,
    anxiety = Anxiety_Score,
    stress = Stress_Level,
    depression = Depression_Score,
    age = Age,
    gender = Gender,
    finance = Financial_Stress,
    meditate = Meditation,
    therapy = Therapy
  )


# Convert relevant character columns to factors
data$gender <- as.factor(data$gender)
data$meditate <- as.factor(data$meditate)
data$therapy <- as.factor(data$therapy)


# Scale continuous variables for better comparison of coefficients
data <- data %>%
  mutate(
    sleep = scale(sleep),
    activity = scale(activity),
    support = scale(support),
    age = scale(age),
    finance = scale(finance)
  )



# Select only the variables we plan to use in analysis
data_final <- data %>%
  select(anxiety, sleep, activity, support, stress, depression, age, gender, finance, meditate, therapy)


# View the first few rows
head(data_final)

#---------   Specification Curve Analyses   --------------

# Load necessary libraries
library(igraph)
library(specr)

# We're using the 'data_final' dataset prepared earlier.



# Set up specification analysis with meditation subgroup

specs <- setup(
  data = data_final,
  y = "anxiety",                            # Dependent variable
  x = c("sleep", "activity", "support"),    # Independent variables
  model = "lm",                             # Linear regression
  controls = c("age", "gender", "finance"), # Control variables
  subsets = list(meditate = c("0", "1"))    # Subgroups: meditation = yes/no
)

# Explanation:
# This setup tells R to run the full set of models twice — once for people who don't meditate,
# and once for people who do. This helps us see if meditation changes the impact
# of sleep, physical activity, and social support on anxiety.

# Run specification curve analysis
results <- specr(specs)

# Plot the results
plot(results)

# View summary statistics
summary(results, type = "curve",
        group="x",
        stats=lst(median,mean,min,max))


# Convert specr result to a usable data frame
spec_df <- as.data.frame(results)

# Add a simple model index to the dataframe for plotting (just row numbers)
spec_df$model_id <- 1:nrow(spec_df)

#---------- Plotting specification curve -----------------

# Plot enhanced specification curve
ggplot(spec_df, aes(x = model_id, y = estimate, color = x)) +
  geom_point(size = 2) +
  geom_errorbar(aes(ymin = conf.low, ymax = conf.high), width = 0.3, alpha = 0.5) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  theme_minimal(base_size = 13) +
  labs(
    title = "Enhanced Specification Curve",
    subtitle = "Effect estimates across 72 model specifications",
    x = "Model Index",
    y = "Coefficient Estimate",
    color = "Predictor"
  ) +
  theme(axis.text.x = element_blank())

#---------- Decision Tree ------------------------

# Load required libraries
library(rpart)
library(rpart.plot)

# Create a decision tree model predicting anxiety
tree_model <- rpart(anxiety ~ sleep + activity + support + age + gender + finance + meditate,
                    data = data_final, method = "anova")

# Plot the decision tree with colors
rpart.plot(tree_model,
           type = 2,                # show split labels at ends
           extra = 101,             # display R² and sample size
           fallen.leaves = TRUE,    
           box.palette = "Blues",   # color gradient
           shadow.col = "gray",     # subtle shadow for boxes
           main = "Decision Tree: Predicting Anxiety")




################################### Part D ###################################



# We'll include: sleep, activity, support, finance, age, gender
model_data2 <- data_final %>%
  select(anxiety, sleep, activity, support, finance, age, gender)

# Splitting the data into 80% training and 20% testing sets
set.seed(123)  # for reproducibility
split2 <- createDataPartition(model_data2$anxiety, p = 0.8, list = FALSE)

train_data2 <- model_data2[split2, ]
test_data2 <- model_data2[-split2, ]

# Fit a linear regression model using training data
model_train2 <- lm(anxiety ~ sleep + activity + support + finance + age + gender,
                   data = train_data2)


summary(model_train2)


# Predicting anxiety values on the test dataset
pred_test2 <- predict(model_train2, newdata = test_data2)



# Calculating actual vs predicted error for test set
actual2 <- test_data2$anxiety
rss2 <- sum((actual2 - pred_test2)^2)  # residual sum of squares
tss2 <- sum((actual2 - mean(actual2))^2)  # total sum of squares

# R-squared value for training data to see how well the model fits
rsq_train2 <- summary(model_train2)$r.squared
cat("Training R-squared:", rsq_train2, "\n")

# R-squared value for test data
rsq_test2 <- 1 - rss2/tss2
cat("Test R-squared:", rsq_test2, "\n")
