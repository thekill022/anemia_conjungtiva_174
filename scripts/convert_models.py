import sys
import types
import collections.abc
import typing

# Patch 1: collections.abc.Callable dengan list args menjadi hashable (Python 3.9.0 bug)
_original_callable_class_getitem = collections.abc.Callable.__class_getitem__


def _patched_callable_class_getitem(cls, args):
    if isinstance(args, tuple) and len(args) == 2:
        params, ret = args
        if isinstance(params, list):
            params = tuple(params)
        args = (params, ret)
    return types.GenericAlias(cls, args)


collections.abc.Callable.__class_getitem__ = classmethod(
    _patched_callable_class_getitem
)

# Patch 2: typing.Callable agar menerima tuple single arg sebagai arg list
# Untuk kompatibilitas dengan TensorFlow yang menulis Callable[T, R]
_original_callable_getitem = typing._CallableType.__getitem__


def _patched_typing_callable_getitem(self, params):
    if isinstance(params, tuple) and len(params) == 2:
        args, result = params
        if not isinstance(args, list) and args is not Ellipsis:
            # Anggap sebagai single argument type
            params = ([args], result)
    return _original_callable_getitem(self, params)


typing._CallableType.__getitem__ = _patched_typing_callable_getitem

import os
import numpy as np
import tensorflow as tf
import onnxruntime as ort


def inspect_onnx_model(onnx_path):
    print(f"\n=== Inspecting ONNX model: {onnx_path} ===")
    session = ort.InferenceSession(onnx_path)

    print("Inputs:")
    for inp in session.get_inputs():
        print(f"  name={inp.name}, shape={inp.shape}, type={inp.type}")

    print("Outputs:")
    for out in session.get_outputs():
        print(f"  name={out.name}, shape={out.shape}, type={out.type}")

    # Test inference dengan dummy input
    input_meta = session.get_inputs()[0]
    input_shape = input_meta.shape
    batch_size = 1
    feature_count = input_shape[-1] if isinstance(input_shape[-1], int) else 5
    dummy_input = np.random.rand(batch_size, feature_count).astype(np.float32)

    outputs = session.run(None, {input_meta.name: dummy_input})
    print(f"Dummy output: {outputs[0]}")
    print(f"Output shape: {outputs[0].shape}")


def convert_keras_to_tflite(keras_path, output_path):
    print(f"\n=== Converting Keras model: {keras_path} ===")
    model = tf.keras.models.load_model(keras_path)

    print("Model summary:")
    model.summary()

    print("\nInput layers:")
    for layer in model.inputs:
        print(f"  {layer.name}, shape={layer.shape}, dtype={layer.dtype}")

    print("\nOutput layers:")
    for layer in model.outputs:
        print(f"  {layer.name}, shape={layer.shape}, dtype={layer.dtype}")

    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]

    tflite_model = converter.convert()

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, 'wb') as f:
        f.write(tflite_model)

    print(f"\nSaved TFLite model to: {output_path}")
    print(f"File size: {os.path.getsize(output_path) / 1024 / 1024:.2f} MB")

    # Verify
    interpreter = tf.lite.Interpreter(model_path=output_path)
    interpreter.allocate_tensors()

    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print("\nTFLite input details:")
    for detail in input_details:
        print(f"  {detail}")

    print("\nTFLite output details:")
    for detail in output_details:
        print(f"  {detail}")


def main():
    downloads_dir = r'C:\Users\HP\Downloads'
    project_assets_dir = r'C:\Users\HP\StudioProjects\final_ucp\assets\models'

    keras_path = os.path.join(downloads_dir, 'anemia_cnn (1).keras')
    onnx_path = os.path.join(downloads_dir, 'anemia_tabular_xgb_mvp_tuned.onnx')
    tflite_output = os.path.join(project_assets_dir, 'mobilenet_v2.tflite')

    inspect_onnx_model(onnx_path)
    convert_keras_to_tflite(keras_path, tflite_output)

    print("\n=== Done ===")


if __name__ == '__main__':
    main()
