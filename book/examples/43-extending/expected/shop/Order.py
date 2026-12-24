# A record of shop. Do not edit.
from dataclasses import dataclass
from Customer import Customer


@dataclass
class Order:
    customer: Customer = None
    placed_on: str = None
    paid: bool = None
