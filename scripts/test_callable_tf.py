import typing as tp
from typing import Optional, Callable, Any

_ct = getattr(tp, '_CallableType', tp.Callable)
_orig_callable_getitem = _ct.__getitem__

def _callable_getitem(self, params):
    args, result = params
    if isinstance(args, tuple):
        params = (list(args), result)
    return _orig_callable_getitem(self, params)

_ct.__getitem__ = _callable_getitem

from google.protobuf import message
expr = Optional[Callable[[Any], message.Message]]
print(expr)
print('hash', hash(expr))
