import joblib
pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
data = joblib.load(pkl_path)
model = data['model']
preprocess = model.named_steps['preprocess']
print('preprocess attrs:', dir(preprocess))
print('fitted? hasattr transform_', hasattr(preprocess, 'transformers_'))
if hasattr(preprocess, 'transformers_'):
    for name, transformer, cols in preprocess.transformers_:
        print('--- fitted', name, cols)
        print(type(transformer))
        if name == 'num':
            imp = transformer.named_steps['imputer']
            scaler = transformer.named_steps['scaler']
            print('statistics:', getattr(imp, 'statistics_', None))
            print('mean:', getattr(scaler, 'mean_', None))
            print('scale:', getattr(scaler, 'scale_', None))
        elif name == 'cat':
            imp = transformer.named_steps['imputer']
            ohe = transformer.named_steps['onehot']
            print('statistics:', getattr(imp, 'statistics_', None))
            print('categories:', getattr(ohe, 'categories_', None))
