# VL Project Template

A template for VL projects (vvvv gamma 8.1), using a batch file that opens the project in a specific vvvv version.
Set up for more complex and scalable projects with multiple collaborators.

## Environment

Every project contains a main VL file `NewProject.vl` and the main entry point `NewProject.bat`.

The batch file starts the vvvv version the project uses and opens `NewProject.vl`. Therefore it is the file that should be opened everytime one is working on the project.

If the specific vvvv version can not be found on your computer, you need to download and install it manually. Feel free to change the vvvv version in the batch file, if the project requires a different version. Just make sure that everybody working on the project is informed about this step and downloads the right version of vvvv.

Additionally, the `vvvv.bat` file starts the same vvvv version without opening a document. Without a document vvvv doesn't pick up the project's `nuget.config`, so feeds listed only there are not available until you open a document of the project.

## Packages (Packman)

From vvvv 8.0 on, packs are managed by Packman and live in the system NuGet cache in `%USERPROFILE%\.nuget\packages`, not in the project. The documents reference their packs; when someone opens the project on another computer, vvvv downloads the missing ones. `NewProject.vl` references `VL.CoreLib` without a fixed version, so it uses the one that ships with the vvvv version from the batch file. That only works for packs that ship with vvvv. A pack from a feed needs a version, either in the document or in `Directory.Packages.props` (see [Pinning pack versions](#pinning-pack-versions)); otherwise the document doesn't compile and the log shows `No version was provided for <pack>`. Changing a pack's version needs a restart of vvvv. See [Packman](https://thegraybook.vvvv.org/reference/hde/packman.html) in the Gray Book.

The package sources are set in `nuget.config` next to `NewProject.vl`. The template lists nuget.org only; add further feeds there if the project needs them.

### Pinning pack versions

To make sure everybody working on the project uses the same versions of the packs that don't ship with vvvv, set them centrally in a `Directory.Packages.props` next to `NewProject.vl` (or in a parent folder) and commit it:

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

Packs that ship with vvvv have a fixed version per vvvv release, so they are pinned by the vvvv version in the batch file. See [Project setup](https://thegraybook.vvvv.org/reference/best-practice/project-setup.html) in the Gray Book.

### Migrating a project from the 7.x template

Projects made from the earlier template keep their packs in a `nugets` folder and pass `--nuget-path` in their batch files. To move such a project to vvvv 8.x, remove `--nuget-path "%~dp0nugets"` from `NewProject.bat` and `vvvv.bat`, delete the `nugets` folder (and remove it from Git), and add `nuget.config` from this template. On the first start vvvv downloads the referenced packs into the NuGet cache. Pin the versions the project relied on as described above.

### Private feeds

`nuget.config` is versioned, so it must never hold credentials. If a feed needs them (GitHub Packages, for example, needs a token with `read:packages` even for reading), put them in your user-level NuGet config, outside the repo, under the same source name as in `nuget.config` (NuGet matches credentials to a source by name):

```powershell
dotnet nuget add source <feed-url> --name <source-name> --username <user> --password <token> --store-password-in-clear-text --configfile "$env:APPDATA\NuGet\NuGet.Config"
```

If the source exists there already, use `dotnet nuget update source <source-name>` with the same options. A missing or expired token doesn't stop vvvv from starting. As long as the packs are in the NuGet cache, nothing seems wrong; once a pack has to be downloaded from that feed, the log shows a warning and then `Unable to find package <pack>`, and the document doesn't compile. On GitHub Packages the warning reads `Your request could not be authenticated by the GitHub Packages service`.

## Structure

The template also contains some standard folders `assets` `rnd` `vl` and an empty placeholder file inside of each if it is empty, so that it gets picked up by Git. The placeholder file can be safely deleted, also the folder itself if it is not to be used within the project.

- `assets` should contain any files like images, videos, fonts that will be picked up and used by the VL application, and are not managed by an external asset provider. You might consider to organize assets by their type, so feel free to create sub folders like `images` `videos` `fonts`.
- `rnd` should be used to save research and tests patches that were developed in the scope of a project and/or showcase several possible solutions, but are not part of the project itself. Just make sure that these files are also opened in the same vvvv version as the rest of the project.
- `vl` contains VL file dependencies that are referenced and used by the project.

### Setting up a new VL project

After creating a new repository based on this template, you need to manually change the name of both the main VL file and the batch file to the name of the project. Also make sure to change the name of the main entry file inside of the batch file!

## Advanced techniques

### VL file dependencies

When working on a project, it might grow and get more complex, so it would make sense to split it into more file dependencies, that are picked up by the project. A file dependency in general is just a VL file containing definitions that can be used in the main project when setting a reference to the dependency.

It is generally good practice to only store definitions like classes, records and process nodes inside file dependencies and not in the main VL file. The main VL file on the other hand does only call these operations on the application side, but does not store any definitions itself. Like that, we ensure modularity and exchangeability, and also open up for other contributors to projects. 

https://thegraybook.vvvv.org/reference/best-practice/version-control.html#version-control-with-git

### Package repositories / Git submodules

In case your project needs to use a VL library from source (often the case when using a fork of VL.Fuse in a project), please add them to a folder called `package-repositories` inside of your project and include it in the batch file. Don’t forget to add the libraries to the `--editable-packages` flag, otherwise they will be pre-compiled in your project. (Since vvvv 8.0, opening a document that belongs to a pack makes that pack editable on its own; the flag is still needed when the pack is only used from the project's documents.) Afterwards use a Git client that supports submodules.

```bat
@echo off
echo Starting vvvv 8.1...
timeout 3
start "" "C:\Program Files\vvvv\vvvv_gamma_8.1-win-x64\vvvv.exe" --allowmultiple --package-repositories "%~dp0package-repositories" --editable-packages VL.Fuse --open "%~dp0NewProject.vl"
exit
```
