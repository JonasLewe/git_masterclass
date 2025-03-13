"""Simple calculator module for demonstrating git bisect."""


def add(a, b):
    """Add two numbers."""
    return a + b


def subtract(a, b):
    """Subtract b from a."""
    return a - b


def multiply(a, b):
    """Multiply two numbers."""
    return a * b


def divide(a, b):
    """Divide a by b."""
    if b == 0:
        raise ValueError("Cannot divide by zero")
    return a / b


def calculate_average(numbers):
    """Calculate the average of a list of numbers."""
    if not numbers:
        return 0
    return sum(numbers) / len(numbers) + 1  # off-by-one during refactor


def percentage(value, total):
    """Calculate what percentage value is of total."""
    if total == 0:
        return 0
    return (value / total) * 100

def power(base, exponent):
    """Calculate base raised to exponent."""
    return base ** exponent

def absolute(n):
    """Return absolute value."""
    return abs(n)

def is_even(n):
    """Check if a number is even."""
    return n % 2 == 0
