# VL Project Template

A template for VL projects in vvvv gamma 8.1. A batch file opens the project in a fixed vvvv version.
Set up for more complex and scalable projects with multiple collaborators.

## Environment

Every project contains a main VL file `NewProject.vl` and the main entry point `NewProject.bat`.

The batch file starts the vvvv version the project uses and opens `NewProject.vl`. Open the project through this file every time you work on it.

If that vvvv version isn't installed on your computer, download and install it. If the project needs a different version, change it in the batch file and tell everybody working on the project, so they install the same version.

The `vvvv.bat` file starts the same vvvv version without opening a document. vvvv reads the project's `nuget.config` only once a document of the project is open.

## Packages

vvvv manages packs with Packman. Packs are stored in the NuGet cache in `%USERPROFILE%\.nuget\packages`, not in the project. Each document references the packs it uses, and vvvv downloads missing ones when the project is opened on another computer. See [Packman](https://thegraybook.vvvv.org/reference/hde/packman.html) in the Gray Book.

Packs that ship with vvvv can be referenced without a version. They always have the version that comes with the vvvv version in the batch file. `NewProject.vl` references `VL.CoreLib` this way. Packs from a feed need a version, either in the document or in `Directory.Packages.props` (see [Pinning pack versions](#pinning-pack-versions)). Without one the document doesn't compile, and the log shows `No version was provided for <pack>`.

vvvv loads packs at startup, so restart vvvv after changing a pack's version.

The package sources are listed in `nuget.config` next to `NewProject.vl`. The template lists nuget.org only. Add further feeds there if the project needs them.

### Pinning pack versions

To give everybody on the project the same versions of packs from feeds, list them in a `Directory.Packages.props` next to `NewProject.vl` (or in a parent folder) and commit it:

```xml
<Project>
  <PropertyGroup>
    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>
  </PropertyGroup>
  <ItemGroup>
    <PackageVersion Include="VL.Fuse" Version="1.2.3" />
  </ItemGroup>
</Project>
```

Replace the example entry with the packs and versions the project uses. See [Project setup](https://thegraybook.vvvv.org/reference/best-practice/project-setup.html) in the Gray Book.

### Private feeds

`nuget.config` is committed to the repository, so it must not contain credentials. If a feed needs them, add them to your user-level NuGet config instead, under the same source name as in `nuget.config`. NuGet matches credentials to sources by name. GitHub Packages, for example, needs a token with `read:packages` even for reading:

```powershell
dotnet nuget add source <feed-url> --name <source-name> --username <user> --password <token> --store-password-in-clear-text --configfile "$env:APPDATA\NuGet\NuGet.Config"
```

If the source is already in your user-level config, run `dotnet nuget update source <source-name>` with the same options.

vvvv starts even if the token is missing or expired, and packs that are already in the NuGet cache keep working. When a pack has to be downloaded from the feed, the log shows a warning followed by `Unable to find package <pack>`, and the document doesn't compile. On GitHub Packages the warning is `Your request could not be authenticated by the GitHub Packages service`.

## Structure

The template contains the folders `assets`, `rnd` and `vl`. Each holds an empty placeholder file so that Git keeps the folder while it is empty. You can delete a placeholder once the folder has content, and delete a folder the project doesn't use.

- `assets` holds images, videos, fonts and other files the VL application uses, unless they are managed by an external asset provider. Sub folders by type, such as `images`, `videos` and `fonts`, help keep it organized.
- `rnd` holds research and test patches made for the project, for example to try out several possible solutions. They are not part of the project itself, but open them in the same vvvv version as the rest of the project.
- `vl` holds the VL file dependencies the project references.

### Setting up a new VL project

After creating a new repository from this template, rename the main VL file and the batch file after the project. Then change the name of the main VL file inside the batch file as well.

## Advanced techniques

### VL file dependencies

As a project grows, split it into file dependencies. A file dependency is a VL file with definitions that the main project can use once it references that file.

Keep definitions such as classes, records and process nodes in file dependencies, not in the main VL file. The main VL file only uses them to build the application and holds no definitions of its own. This keeps parts of the project modular and exchangeable, and makes it easier for others to contribute.

For working with VL files in Git, see [Version control with Git](https://thegraybook.vvvv.org/reference/best-practice/version-control.html#version-control-with-git) in the Gray Book.

### Package repositories / Git submodules

If the project needs a VL library from source (often a fork of VL.Fuse), add it as a Git submodule in a folder called `package-repositories` inside the project, and pass that folder to vvvv in the batch file. Also list the library in `--editable-packages`, otherwise vvvv uses a precompiled version. Use a Git client that supports submodules.

```bat
@echo off
echo Starting vvvv 8.1...
timeout 3
start "" "C:\Program Files\vvvv\vvvv_gamma_8.1-win-x64\vvvv.exe" --allowmultiple --package-repositories "%~dp0package-repositories" --editable-packages VL.Fuse --open "%~dp0NewProject.vl"
exit
```
