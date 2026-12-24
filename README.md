# makefile-win32-clang
Template for a Win32 C/C++ project with GNU Make (with Clang as the compiler). This is not as easy or trivial as it sounds setting the correct variables to link to win32 libraries is rather complicated.

And I thought I would stick to Makefile for a project because it's nice and simple... This small template aims to make this simplicity the reality so that no poor developer has to spend 2 days figuring out how to compile a basic Win32 Hello World app!

## Requirements

- OS: Windows (obviously)
- Visual Studio 2017+
- Git Bash
- GNU Make (e.g. the one that comes with [chocolatey](https://chocolatey.org/) seems to work great)
- Clang

## How it works
### The process in detail

The process for linking goes like this (compilation is the usual):
- Find `vswhere.exe` from a few places it might be
- Run `vswhere.exe` to find a Visual Studio installation that has `vcvarsall.bat`
- Run the found `vcvarsall.bat` to get the variables required to link the Windows SDK (`user32.lib`, etc.)
- Extract the environment variables from the `cmd.exe` session that ran `vcvarsall.bat`
- Run `clang` as the linker with the environment variables copied from the above step
  - We run `clang` so that flags such as `-g` and `-flto` are interpreted correctly, for consistency in argument style with the compilation step
  - `clang` then calls `link.exe` after converting the arguments to Microsoft-style arguments, and passes along the environment variables we set so that `link.exe` can do its thing

### Useful resources

- The C compiler interface in [Python's `distutils`](https://github.com/pypa/setuptools/blob/049ae8e3083514378aedb352a2017fbc306bd126/setuptools/_distutils/compilers/C/msvc.py#L68) contains much of this process and I have drawn heavy inspiration from these
- The help messages for `vswhere.exe` and `vcvarsall.bat`, and the [MSVC documentation](https://learn.microsoft.com/en-us/cpp/build/building-on-the-command-line?view=msvc-180)

## Using other compilers
- GCC: you can probably get it working with a bit of effort (need to change `-Wl,/SUBSYSTEM:WINDOWS` to `-mwindows`, though linker may be troublesome unless you tell it to use link.exe)
- MSVC: should be fine to get working: flags all need changing and `$(WITH_VS_ENV)` must be adding to the compile step but that should hopefully be quite simple 

## Other approaches
- Run `make` from a Visual Studio developer command prompt
  - This should still work with Clang
  - Caveat: `vcvarsall.bat` doesn't work for Git Bash so if you want to use `bash` as your shell... tough luck
  - Caveat: more annoying if you want to compile on CI or as part of a larger script
