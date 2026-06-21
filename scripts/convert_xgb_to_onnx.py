import joblib
import os
import numpy as np
import onnxmltools
from onnxmltools.convert.xgboost.operator_converters.XGBoost import convert_xgboost
from onnxmltools.convert.common.data_types import FloatTensorType

pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
output_path = r'C:\Users\HP\StudioProjects\final_ucp\assets\models\xgboost_model.onnx'

data = joblib.load(pkl_path)
pipeline = data['model']
clf = pipeline.named_steps['clf']

initial_type = [('float_input', FloatTensorType([None, 10]))]
onnx_model = onnxmltools.convert_xgboost(clf, initial_types=initial_type, target_opset=15)

os.makedirs(os.path.dirname(output_path), exist_ok=True)
onnxmltools.utils.save_model(onnx_model, output_path)
print('Saved ONNX model to', output_path, 'size', os.path.getsize(output_path))

# Verify
import onnxruntime as ort
sess = ort.InferenceSession(output_path)
print('inputs:')
for inp in sess.get_inputs():
    print(' ', inp.name, inp.shape, inp.type)
print('outputs:')
for out in sess.get_outputs():
    print(' ', out.name, out.shape, out.type)

sample = np.array([[-0.80969096, -0.24197836, 0.07284063, -0.22169049, -0.18324392, -0.96579033, 1., 0., 1., 0.]], dtype=np.float32)
out = sess.run(None, {sess.get_inputs()[0].name: sample})
print('onnx output:', out)
