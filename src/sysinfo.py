import ctypes
import platform
import sys


def describe_os(system, machine, windows_build=None, linux_pretty=None):
    bits = "64-bit" if machine.lower() in ("amd64", "x86_64", "arm64", "aarch64") else "32-bit"
    if system == "Windows":
        name = "Windows 11" if (windows_build or 0) >= 22000 else "Windows 10"
        return f"{name} {bits}"
    if system == "Linux" and linux_pretty:
        return f"{linux_pretty} {bits}"
    return f"{system} {bits}".strip()


def pc_name() -> str:
    return platform.node()


def os_name() -> str:
    system = platform.system()
    build = sys.getwindowsversion().build if system == "Windows" else None
    pretty = None
    if system == "Linux":
        try:
            pretty = platform.freedesktop_os_release().get("PRETTY_NAME")
        except OSError:
            pass
    return describe_os(system, platform.machine(), build, pretty)


def is_admin() -> bool:
    if sys.platform != "win32":
        return False
    try:
        return bool(ctypes.windll.shell32.IsUserAnAdmin())
    except Exception:
        return False