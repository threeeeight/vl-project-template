# VL Project Template

A template for VL projects in vvvv gamma 8.1. A batch file opens the project in a fixed vvvv version.
Set up for more complex and scalable projects with multiple collaborators.

## Environment

Every project contains a main VL file `NewProject.vl` and the main entry point `NewProject.bat`.

The batch file starts the vvvv version the project uses and opens `NewProject.vl`. Open the project through this file every time you work on it.

If the specific vvvv version cannot be found on your computer, you need to download and install it manually. Feel free to change the vvvv version in the batch file, if the project requires a different version. Just make sure that everybody working on the project is informed about this step and downloads the right version of vvvv.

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

The template also contains some standard folders `assets` `rnd` `vl` and an empty placeholder file inside of each if it is empty, so that it gets picked up by Git. The placeholder file can be safely deleted, also the folder itself if it is not to be used within the project.

- `assets` should contain any files like images, videos, fonts that will be picked up and used by the VL application, and are not managed by an external asset provider. You might consider to organize assets by their type, so feel free to create sub folders like `images` `videos` `fonts`.
- `rnd` should be used to save research and test patches that were developed in the scope of a project and/or showcase several possible solutions, but are not part of the project itself. Just make sure that these files are also opened in the same vvvv version as the rest of the project.
- `vl` contains VL file dependencies that are referenced and used by the project.

### Setting up a new VL project

After creating a new repository based on this template, you need to manually change the name of both the main VL file and the batch file to the name of the project. Also make sure to change the name of the main entry file inside of the batch file!

## Advanced techniques

### VL file dependencies

When working on a project, it might grow and get more complex, so it would make sense to split it into more file dependencies, that are picked up by the project. A file dependency in general is just a VL file containing definitions that can be used in the main project when setting a reference to the dependency.

It is generally good practice to only store definitions like classes, records and process nodes inside file dependencies and not in the main VL file. The main VL file on the other hand does only call these operations on the application side, but does not store any definitions itself. Like that, we ensure modularity and exchangeability, and also open up for other contributors to projects. 

https://thegraybook.vvvv.org/reference/best-practice/version-control.html#version-control-with-git

### Package repositories / Git submodules

In case your project needs to use a VL library from source (often the case when using a fork of VL.Fuse in a project), please add them to a folder called `package-repositories` inside of your project and include it in the batch file. Don’t forget to add the libraries to the `--editable-packages` flag, otherwise they will be pre-compiled in your project. Afterwards use a Git client that supports submodules.

```bat
@echo off
echo Starting vvvv 8.1...
timeout 3
start "" "C:\Program Files\vvvv\vvvv_gamma_8.1-win-x64\vvvv.exe" --allowmultiple --package-repositories "%~dp0package-repositories" --editable-packages VL.Fuse --open "%~dp0NewProject.vl"
exit
```
