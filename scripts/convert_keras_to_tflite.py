import sys
import types
import collections.abc
import typing

# Patch untuk Python 3.9.0 agar TensorFlow 2.18 bisa import
# Patch 1: collections.abc.Callable dengan list args menjadi hashable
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
_original_callable_getitem = typing._CallableType.__getitem__


def _patched_typing_callable_getitem(self, params):
    if isinstance(params, tuple) and len(params) == 2:
        args, result = params
        if not isinstance(args, list) and args is not Ellipsis:
            params = ([args], result)
    return _original_callable_getitem(self, params)


typing._CallableType.__getitem__ = _patched_typing_callable_getitem

import os
import tensorflow as tf
from keras.src.layers.core.dense import Dense as KerasDense

# Patch untuk kompatibilitas model yang disimpan dengan Keras versi lebih baru
_original_dense_init = KerasDense.__init__


def _patched_dense_init(self, units, activation=None, **kwargs):
    kwargs.pop('quantization_config', None)
    _original_dense_init(self, units, activation=activation, **kwargs)


KerasDense.__init__ = _patched_dense_init


def convert_keras_to_tflite(keras_path, output_path):
    print(f"Converting Keras model: {keras_path}")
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
        print(f"  name={detail['name']}, shape={detail['shape']}, dtype={detail['dtype']}")

    print("\nTFLite output details:")
    for detail in output_details:
        print(f"  name={detail['name']}, shape={detail['shape']}, dtype={detail['dtype']}")


if __name__ == '__main__':
    downloads_dir = r'C:\Users\HP\Downloads'
    project_assets_dir = r'C:\Users\HP\StudioProjects\final_ucp\assets\models'

    keras_path = os.path.join(downloads_dir, 'anemia_cnn (1).keras')
    tflite_output = os.path.join(project_assets_dir, 'mobilenet_v2.tflite')

    convert_keras_to_tflite(keras_path, tflite_output)
