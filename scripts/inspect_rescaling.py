import typing as tp
from typing import Callable, Any

# --- Python 3.9 typing compatibility patches ---
_ct = getattr(tp, '_CallableType', tp.Callable)
_orig_callable_getitem = _ct.__getitem__

def _callable_getitem(self, params):
    args, result = params
    if isinstance(args, list):
        params = (tuple(args), result)
    return _orig_callable_getitem(self, params)

_ct.__getitem__ = _callable_getitem

# --- Keras Dense config compatibility patch ---
import keras
_orig_dense_from_config = keras.layers.Dense.from_config
@classmethod
def _dense_from_config(cls, config):
    config.pop('quantization_config', None)
    return _orig_dense_from_config(config)
keras.layers.Dense.from_config = _dense_from_config

import tensorflow as tf

model = tf.keras.models.load_model(r'C:\Users\HP\Downloads\anemia_cnn (1).keras')
for layer in model.layers:
    print(layer.name, type(layer).__name__)
    if hasattr(layer, 'get_config'):
        print('  config:', layer.get_config())
