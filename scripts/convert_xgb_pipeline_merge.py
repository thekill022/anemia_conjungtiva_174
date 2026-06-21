import joblib
import os
import numpy as np
import pandas as pd
import onnxmltools
from skl2onnx import convert_sklearn
from skl2onnx.common.data_types import FloatTensorType
from onnxmltools.convert.common.data_types import FloatTensorType as OrtFloatTensorType
import onnx

pkl_path = r'C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned (1).pkl'
output_path = r'C:\Users\HP\StudioProjects\final_ucp\assets\models\xgboost_model.onnx'

data = joblib.load(pkl_path)
pipeline = data['model']
features = data['features']
print('features', features)

preprocess = pipeline.named_steps['preprocess']
clf = pipeline.named_steps['clf']

# Convert preprocessing only
preprocess_types = [(f, FloatTensorType([None, 1])) for f in features]
preproc_onnx = convert_sklearn(preprocess, initial_types=preprocess_types, target_opset=15)
print('preproc inputs:', [i.name for i in preproc_onnx.graph.input])
print('preproc outputs:', [o.name for o in preproc_onnx.graph.output])

# Convert classifier
clf_types = [('float_input', OrtFloatTensorType([None, 10]))]
clf_onnx = onnxmltools.convert_xgboost(clf, initial_types=clf_types, target_opset=15)
print('clf inputs:', [i.name for i in clf_onnx.graph.input])
print('clf outputs:', [o.name for o in clf_onnx.graph.output])

# Merge
merged = onnx.compose.merge_models(
    preproc_onnx,
    clf_onnx,
    io_map=[(preproc_onnx.graph.output[0].name, clf_onnx.graph.input[0].name)],
)
onnx.save(merged, output_path)
print('Saved merged ONNX to', output_path, 'size', os.path.getsize(output_path))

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
feed = {inp.name: sample[[inp.name]].values.astype(np.float32) for inp in sess.get_inputs()}
out = sess.run(None, feed)
print('onnx output:', out)
