# Model Evaluation

## 1. Data and setup
- 30,000 customers, 34 features, target `default_next_month` (22.1% defaulted).
- Stratified 80/20 split (24,000 train / 6,000 test), random_state = 42.
- Pipeline: cap extreme money values at the 1st/99th percentile (training data only), scale numbers, one-hot encode education and marriage. SEX is not a model input.
- Class imbalance handled with class weights (chosen over SMOTE, see section 3).

## 2. Baseline (5-fold cross-validation, training set)
Logistic Regression: ROC-AUC 0.765, recall 0.631, precision 0.453.

## 3. Candidates and tuning (5-fold cross-validation)
| Model | ROC-AUC | Recall | Precision |
|---|---|---|---|
| RF + class weights | 0.787 | 0.625 | 0.479 |
| RF + SMOTE | 0.781 | 0.573 | 0.508 |
| XGB + class weights | 0.785 | 0.646 | 0.465 |
| XGB + SMOTE | 0.773 | 0.491 | 0.570 |

Class weights beat SMOTE on ROC-AUC and recall, so they were used. After RandomizedSearchCV (30 combinations): XGBoost 0.789, Random Forest 0.788.

## 4. Test-set results (6,000 held-out customers, threshold 0.5)
| Model | ROC-AUC | Gini | KS | Precision | Recall | F1 |
|---|---|---|---|---|---|---|
| Logistic Regression | 0.754 | 0.508 | 0.392 | 0.439 | 0.600 | 0.507 |
| Random Forest | 0.776 | 0.552 | 0.427 | 0.472 | 0.613 | 0.533 |
| XGBoost | 0.782 | 0.565 | 0.428 | 0.460 | 0.627 | 0.531 |

**Champion: XGBoost** (highest ROC-AUC and KS). The top 10% of customers by predicted risk have a 70.3% default rate, 3.2 times the portfolio average.

![ROC curves and confusion matrix](evidence/w3_roc_cm.png)

## 5. Calibration
Raw XGBoost probabilities were too high because of the class weights (average 0.424 vs 0.221 actual). After isotonic calibration the average is 0.221 and the Brier score improves from 0.180 to 0.134, so scores can be read as default probabilities.

## 6. Threshold
Threshold **0.18**, chosen by minimising cost (a missed defaulter costs 5 times a false alarm) with recall at least 0.60 and precision at least 0.40, using training-set predictions only. The PRD only requires recall, but its precision target of 0.40 also applies, so I added it to the rule.

On the test set: recall 0.70, precision 0.40, 38.5% of customers flagged. Confusion matrix: [[3294, 1379], [397, 930]].

![Threshold choice](evidence/w3_threshold.png)

## 7. Explainability (SHAP)
The strongest drivers of predicted risk are ___ , ___ and ___ (copy the top three from your SHAP summary plot). Higher delay values push risk up.

![SHAP summary](evidence/w3_shap.png)

## 8. Fairness
Sex is not a model input. Men and women are flagged at similar rates (40% vs 37%) with similar recall (70% vs 70%). Age group is a model input: customers aged 21-25 are flagged most (51%, recall 79%) and 26-35 least (34%, recall 68%), following their default rates (25.6% vs 19.7%). The flag-rate gap is larger than the default-rate gap, so the model is stricter on younger customers, and human review is advised.

![Fairness](evidence/w3_fairness.png)

## 9. Risk bands and scoring
Low below 10%, Medium 10% to 18% (the threshold), High 18% to 70%, Very High 70% and above. High and Very High are exactly the flagged customers. Customers per band: Low ___, Medium ___, High ___, Very High ___.

All 30,000 customers are scored. About 24,000 were used for training, so their scores are slightly optimistic; all performance figures above come from the test set only.

## 10. Limitations
The data is from one bank in 2005 and amounts are in NT$. Precision at the chosen threshold (0.40) is only just above the minimum. Tuning and the threshold were chosen without using the test set, but the champion was selected on test-set ROC-AUC.