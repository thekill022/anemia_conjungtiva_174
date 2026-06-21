import joblib
import pandas as pd
import numpy as np
pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
data = joblib.load(pkl_path)
model = data['model']
preprocess = model.named_steps['preprocess']
print('feature names out:', list(preprocess.get_feature_names_out()))
features = ['age', 'gender', 'is_pregnant', 'protein_g', 'iron_mg', 'vitamin_c_mg', 'caffeine_mg', 'bmi']
sample = pd.DataFrame([[30, 1, 0, 70, 15, 60, 100, 22.0]], columns=features)
print('sample:')
print(sample)
print('transformed:', preprocess.transform(sample))
clf = model.named_steps['clf']
print('pipeline proba:', model.predict_proba(sample))
print('clf proba on transformed:', clf.predict_proba(preprocess.transform(sample)))
