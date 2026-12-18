"""Checkout total calculations: coupon discounts applied before sales tax."""

from __future__ import annotations

import pytest

from src.billing.calculator import add_tax
from src.billing.discounts import apply_coupon

SALES_TAX_RATE = 0.0875


def checkout_total(subtotal: float, coupon_percent: float) -> float:
    return add_tax(apply_coupon(subtotal, coupon_percent), SALES_TAX_RATE)


def test_checkout_total_applies_coupon_before_tax():
    total = checkout_total(120.00, 0.10)
    assert total == 117.45, (
        "Checkout total for a $120.00 cart with a 10% coupon should be $117.45 "
        f"(coupon applied before 8.75% sales tax), got ${total:.2f}"
    )


def test_checkout_total_without_coupon_only_adds_tax():
    total = checkout_total(120.00, 0.0)
    assert total == 130.50, f"Expected $130.50 with no coupon, got ${total:.2f}"


@pytest.mark.parametrize("coupon_percent", [1.0, 1.5])
def test_full_coupon_never_produces_negative_total(coupon_percent):
    total = checkout_total(120.00, coupon_percent)
    assert total == 0.0, f"A {coupon_percent:.0%} coupon should zero the cart, got ${total:.2f}"
