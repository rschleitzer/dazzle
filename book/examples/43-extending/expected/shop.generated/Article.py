# A record of shop. Do not edit.
from dataclasses import dataclass


@dataclass
class Article:
    title: str = None
    price_cents: int = None
