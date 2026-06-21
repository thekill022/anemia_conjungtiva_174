import joblib, json, numpy as np, os

pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
data = joblib.load(pkl_path)
model = data['model']
features = data['features']
print('features:', features)
print('threshold:', data.get('threshold'))
print('model type:', type(model))
print('steps:', model.steps)
preprocess = model.named_steps['preprocess']
print('transformers:', preprocess.transformers)
for name, transformer, cols in preprocess.transformers:
    print('---', name, cols)
    print(type(transformer))
    if hasattr(transformer, 'named_steps'):
        for sname, step in transformer.named_steps.items():
            print('  step', sname, type(step))
            if hasattr(step, 'statistics_'):
                print('    statistics_', step.statistics_)
            if hasattr(step, 'mean_'):
                print('    mean_', step.mean_.tolist())
            if hasattr(step, 'scale_'):
                print('    scale_', step.scale_.tolist())
            if hasattr(step, 'categories_'):
                print('    categories_', [list(c) for c in step.categories_])
clf = model.named_steps['clf']
print('classifier type', type(clf))
print('classes_', clf.classes_.tolist())
print('n_features_in_', clf.n_features_in_)
print('feature_names_in_', getattr(clf, 'feature_names_in_', None))
