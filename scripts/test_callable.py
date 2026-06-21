import typing as tp
from typing import Optional, Callable, Any

class M: pass
expr = Optional[Callable[[Any], M]]
print(expr, type(expr))
print('hash', hash(expr))
