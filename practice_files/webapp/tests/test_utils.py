"""Tests for utility functions."""

import pytest
from datetime import datetime

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.utils import validate_priority, slugify, format_timestamp, truncate, parse_date


class TestValidatePriority:
    def test_valid_priorities(self):
        for p in ("low", "medium", "high", "critical"):
            assert validate_priority(p) == p

    def test_invalid_priority(self):
        with pytest.raises(ValueError):
            validate_priority("urgent")


class TestSlugify:
    def test_basic_slug(self):
        assert slugify("Hello World") == "hello-world"

    def test_special_characters(self):
        assert slugify("Hello, World!") == "hello-world"

    def test_multiple_spaces(self):
        assert slugify("hello   world") == "hello-world"


class TestFormatTimestamp:
    def test_format_none(self):
        assert format_timestamp(None) == "N/A"

    def test_format_datetime(self):
        dt = datetime(2025, 1, 15, 10, 30, 0)
        assert format_timestamp(dt) == "2025-01-15 10:30:00"


class TestTruncate:
    def test_short_text(self):
        assert truncate("hello", 50) == "hello"

    def test_long_text(self):
        result = truncate("a" * 100, 50)
        assert len(result) == 50
        assert result.endswith("...")


class TestParseDate:
    def test_iso_format(self):
        result = parse_date("2025-01-15")
        assert result == datetime(2025, 1, 15)

    def test_invalid_format(self):
        with pytest.raises(ValueError):
            parse_date("not-a-date")
