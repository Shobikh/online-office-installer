import sys

import pytest

import sysinfo
from sysinfo import describe_os


@pytest.mark.parametrize(
    "build, expected",
    [
        (19045, "Windows 10 64-bit"),
        (21999, "Windows 10 64-bit"),
        (22000, "Windows 11 64-bit"),
        (26100, "Windows 11 64-bit"),
    ],
)
def test_windows_10_vs_11_dari_nomor_build(build, expected):
    assert describe_os("Windows", "AMD64", windows_build=build) == expected


def test_windows_32_bit():
    assert describe_os("Windows", "x86", windows_build=19045) == "Windows 10 32-bit"


def test_linux_memakai_pretty_name():
    assert describe_os("Linux", "x86_64", linux_pretty="Kubuntu 24.04 LTS") == "Kubuntu 24.04 LTS 64-bit"


def test_sistem_lain_tidak_error():
    assert describe_os("Darwin", "arm64") == "Darwin 64-bit"


def test_pc_name_dan_os_name_berupa_teks_tak_kosong():
    assert sysinfo.pc_name()
    assert sysinfo.os_name()


def test_is_admin_false_di_non_windows(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    assert sysinfo.is_admin() is False