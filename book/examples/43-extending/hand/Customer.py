# A record of shop. Do not edit.
from dataclasses import dataclass, field


@dataclass
class Customer:
    full_name: str = None
    email: str = None
    orders: list["Order"] = field(default_factory=list)
