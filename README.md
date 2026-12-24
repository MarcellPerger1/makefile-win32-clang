# makefile-win32-clang
Template for a Win32 C/C++ project with GNU Make (with Clang as the compiler). This is not as easy or trivial as it sounds setting the correct variables to link to win32 libraries is rather complicated.

The process for linking goes like this (compilation is the usual):
- Find `vswhere.exe` from a few places it might be
- Run `vswhere.exe` to find a Visual Studio installation that has `vcvarsall.bat`
- Run the found `vcvarsall.bat` to get the variables required to link the Windows SDK (`user32.lib`, etc.)
- Extract the environment variables from the `cmd.exe` session that ran `vcvarsall.bat`
- Run `clang` as the linker with the environment variables copied from the above step
  - We run `clang` so that flags such as `-g` and `-flto` are interpreted correctly, for consistency in argument style with the compilation step
  - `clang` then calls `link.exe` after converting the arguments to Microsoft-style arguments, and passes along the environment variables we set so that `link.exe` can do its thing
