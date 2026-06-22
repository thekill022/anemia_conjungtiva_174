import joblib
import numpy as np
from onnxmltools.convert.xgboost.operator_converters.XGBoost import convert_xgboost
from onnxmltools.convert.xgboost.shape_calculators.Classifier import (
    calculate_xgboost_classifier_output_shapes as _calc,
)
from skl2onnx import update_registered_converter, convert_sklearn
from skl2onnx.common.data_types import FloatTensorType as SklFloatTensorType
from xgboost import XGBClassifier
import onnx

# Wrapper shape calculator accepting skl2onnx data types
def calculate_xgboost_classifier_output_shapes(operator):
    from onnxmltools.convert.common.data_types import (
        FloatTensorType as OnnxFloat,
    )
    from skl2onnx.common.data_types import FloatTensorType as SklFloat

    for inp in operator.inputs:
        if isinstance(inp.type, SklFloat):
            inp.type = OnnxFloat(inp.type.shape)
    _calc(operator)


# Register XGBClassifier converter into sklearn-onnx so it can be converted inside a Pipeline
update_registered_converter(
    XGBClassifier,
    "XGBClassifier",
    calculate_xgboost_classifier_output_shapes,
    convert_xgboost,
    options={"nocl": [True, False], "zipmap": [True, False, "columns"]},
)

artifact = joblib.load(r"C:\Users\HP\Downloads\anemia_tabular_xgb_mvp_tuned.onnx")
model = artifact["model"]
features = artifact["features"]
print("Features:", features)
print("Model type:", type(model))

initial_types = [(name, SklFloatTensorType([None, 1])) for name in features]

onnx_model = convert_sklearn(
    model,
    initial_types=initial_types,
    target_opset={"": 12, "ai.onnx.ml": 3},
    options={id(model): {"zipmap": False}},
)

output_path = r"C:\Users\HP\StudioProjects\final_ucp\assets\models\anemia_tabular_xgb_mvp_tuned.onnx"
with open(output_path, "wb") as f:
    f.write(onnx_model.SerializeToString())

print(f"ONNX saved to {output_path}")

m = onnx.load(output_path)
onnx.checker.check_model(m)
print("ONNX model valid")
print("Inputs:", [i.name for i in m.graph.input])
print("Outputs:", [o.name for o in m.graph.output])
