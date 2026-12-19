import sys
from pathlib import Path

import pytest
from pydantic import ValidationError

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Lab2" / "backend"))

from main import LunchIn, STATIONS, stations


def test_stations_exist():
    assert len(STATIONS) > 0
    assert STATIONS["Площадь Восстания"] == 999


def test_stations_api():
    result = stations()
    assert len(result) == len(STATIONS)
    assert all("line_name" in station for station in result)


def test_valid_lunch():
    lunch = LunchIn(
        place="Кафе у метро",
        station="Пушкинская",
        description="Суп, котлета и компот",
        price_rub=450,
    )
    assert lunch.price_rub == 450


def test_invalid_price():
    with pytest.raises(ValidationError):
        LunchIn(
            place="Самая дешевая капучинка",
            station="Пушкинская",
            description="Нальют растворимый",
            price_rub=50,
        )


def test_unknown_station():
    with pytest.raises(ValidationError):
        LunchIn(
            place="Заволжский ресторан",
            station="Симонькино",
            description="Деревенский обэд котлетки от Симони",
            price_rub=500,
        )
