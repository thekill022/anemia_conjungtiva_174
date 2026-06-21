import joblib
pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
data = joblib.load(pkl_path)
model = data['model']
preprocess = model.named_steps['preprocess']
for name, transformer, cols in preprocess.transformers:
    print('---', name, cols)
    if name == 'num':
        imp = transformer.named_steps['imputer']
        scaler = transformer.named_steps['scaler']
        print('statistics (median):', imp.statistics_.tolist())
        print('mean:', scaler.mean_.tolist())
        print('scale:', scaler.scale_.tolist())
    elif name == 'cat':
        imp = transformer.named_steps['imputer']
        ohe = transformer.named_steps['onehot']
        print('statistics (most_frequent):', imp.statistics_.tolist())
        print('categories:', [list(c) for c in ohe.categories_])
