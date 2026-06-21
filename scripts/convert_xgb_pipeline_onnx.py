import joblib
import os
import numpy as np
import pandas as pd
import onnxmltools
from skl2onnx.common.data_types import FloatTensorType

pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
output_path = r'C:\Users\HP\StudioProjects\final_ucp\assets\models\xgboost_model.onnx'

data = joblib.load(pkl_path)
pipeline = data['model']
features = data['features']
print('features', features)

initial_type = [('float_input', FloatTensorType([None, len(features)]))]
onnx_model = onnxmltools.convert_sklearn(pipeline, initial_types=initial_type, target_opset=15)

os.makedirs(os.path.dirname(output_path), exist_ok=True)
onnxmltools.utils.save_model(onnx_model, output_path)
print('Saved pipeline ONNX model to', output_path, 'size', os.path.getsize(output_path))

# Verify
import onnxruntime as ort
sess = ort.InferenceSession(output_path)
print('inputs:')
for inp in sess.get_inputs():
    print(' ', inp.name, inp.shape, inp.type)
print('outputs:')
for out in sess.get_outputs():
    print(' ', out.name, out.shape, out.type)

sample = pd.DataFrame([[30, 1, 0, 70, 15, 60, 100, 22.0]], columns=features)
print('pipeline proba:', pipeline.predict_proba(sample))
out = sess.run(None, {sess.get_inputs()[0].name: sample.values.astype(np.float32)})
print('onnx output:', out)
