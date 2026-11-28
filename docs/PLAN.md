# PLAN.md --- Turn the Existing Arch Setup into an Installable Distribution

## Project objective

Package the existing, working Arch-based system into a bootable,
installable Linux distribution.

The desktop environment and installation script already exist. **This
project is primarily about packaging, integration, reproducible builds,
and testing---not redesigning or rewriting the existing system.**

The initial supported target is:

-   Arch Linux
-   UEFI systems
-   Hyprland as the supported compositor
-   The existing Quickshell-based desktop environment
-   The existing installation script and configuration

Do not claim support for other Wayland compositors until they have
actually been tested.

## Non-negotiable instructions for the agent

1.  **Inspect before changing anything.** Read the repository, identify
    the existing installer, QML, Lua, package lists, scripts, and
    configuration files. Produce a short inventory before making
    changes.
2.  **Preserve the existing desktop environment.** Its QML and Hyprland
    Lua configuration are considered complete. Do not redesign, rename,
    replace, or rewrite them unless a concrete build or runtime issue
    requires a minimal fix.
3.  **Preserve the existing installer.** Reuse the current installation
    script. Do not replace it with a newly generated installer just
    because a different approach seems more convenient.
4.  **Do not invent files, paths, package names, commands, or
    configuration formats.** Inspect the repository and verify against
    current Arch/archiso conventions.
5.  **Do not silently remove features or applications.** If a package is
    unavailable, renamed, or unsuitable, report it and propose a
    replacement before changing the intended experience.
6.  **Keep the first release deliberately narrow.** Hyprland is the
    supported compositor. Do not spend time adding support for GNOME,
    KDE, Sway, or other compositors.
7.  **Make changes incrementally.** Keep the project buildable after
    each major stage. Explain what changed and why.
8.  **Do not run destructive operations on the host.** Never
    repartition, format, overwrite boot entries, install a bootloader to
    a real disk, or modify the host's system configuration without
    explicit human approval.
9.  **Test in a virtual machine first.** A successful ISO build is not
    proof that installation works.
10. **Be transparent about uncertainty.** If something cannot be
    verified, mark it as unverified instead of claiming it works.

## Existing system specification

Treat this as the intended system baseline. Verify exact package names
and existing configuration against the repository before writing the
profile.

  -----------------------------------------------------------------------
  Area                                Intended choice
  ----------------------------------- -----------------------------------
  Base distribution                   Arch Linux

  ISO tooling                         archiso

  Boot manager                        systemd-boot

  Display manager / login manager     ly

  Compositor                          Hyprland

  Desktop shell                       Quickshell

  Desktop shell configuration         Existing QML files

  Compositor configuration            Existing Lua configuration

  Default interactive shell           fish

  Shell prompt                        Starship

  Basic command-line utilities        GNU utilities and the existing
                                      selected tools

  Applications                        Include the existing selected
                                      applications, including Obsidian
                                      and Zen Browser, where packaging
                                      and redistribution allow
  -----------------------------------------------------------------------

The desktop environment is text- and sidebar-oriented, with no
icon-based interface. Preserve its existing visual and interaction
design.

## Phase 0 --- Repository audit

Before implementation:

-   [ ] Inspect the complete repository structure.
-   [ ] Locate the current installation script and all files it
    references.
-   [ ] Locate the Quickshell QML files and their assets.
-   [ ] Locate the Hyprland Lua configuration and any modules it
    imports.
-   [ ] Identify fonts, themes, wallpapers, scripts, services,
    environment variables, and other runtime dependencies.
-   [ ] Identify every application and command the desktop expects to
    exist.
-   [ ] Identify configuration files currently copied from the user's
    home directory or machine.
-   [ ] Identify hard-coded usernames, home-directory paths, device
    names, mount points, and machine-specific assumptions.
-   [ ] Identify external downloads and network requirements.
-   [ ] Check the licence and attribution requirements of any borrowed
    code or installer components, especially anything derived from
    Omarchy. Preserve required copyright and licence notices. Do not
    assume that copying a project 1:1 permits redistribution.
-   [ ] Record any dependencies that are installed manually but are not
    yet declared.

**Deliverable:** a repository inventory and dependency list. Do not
begin restructuring until the existing layout is understood.

## Phase 1 --- Make the existing installation reproducible

The goal is for a clean minimal Arch installation, followed by the
existing installer, to produce the intended system consistently.

-   [ ] Separate the installer's configuration and assets from
    machine-specific state.
-   [ ] Ensure required packages are explicitly declared.
-   [ ] Ensure all files copied into the target system have intentional
    destinations and correct permissions.
-   [ ] Ensure services are enabled deliberately, not accidentally
    inherited from the development machine.
-   [ ] Ensure the installer does not depend on files that exist only on
    the developer's machine.
-   [ ] Check that user creation, home-directory setup, shell selection,
    and ownership are handled correctly.
-   [ ] Check that the fish configuration and Starship prompt are
    installed and activated for the intended user.
-   [ ] Check that the desktop starts through ly and launches the
    intended Hyprland session.
-   [ ] Check that Quickshell starts reliably with the desktop and can
    find all of its QML files, assets, and runtime dependencies.
-   [ ] Check that the Hyprland configuration references valid commands
    and installed dependencies.
-   [ ] Check that the installer can be run again safely where
    practical. Avoid duplicate entries, destructive overwrites, and
    inconsistent state.
-   [ ] Document steps that intentionally require a fresh installation.

**Acceptance criteria:**

-   A clean minimal Arch installation can be configured using the
    existing installer.
-   The resulting system has the expected packages, services, user
    environment, login flow, and desktop.
-   No essential file or dependency is being borrowed accidentally from
    the development machine.

## Phase 2 --- Create the archiso profile

Use the official `archiso` tooling and a suitable upstream profile as
the starting point.

-   [ ] Inspect the installed version of archiso and its current example
    profiles.
-   [ ] Start from the appropriate profile, rather than creating an
    archiso profile from memory.
-   [ ] Create a dedicated distribution profile in the repository.
-   [ ] Add the required package manifest.
-   [ ] Configure the live environment and its user experience.
-   [ ] Include the installer and every file it needs in the live image.
-   [ ] Include the desktop environment's QML, Lua, assets, scripts, and
    configuration files in deliberate locations.
-   [ ] Configure the live environment's networking and storage tools
    needed by the installer.
-   [ ] Configure systemd-boot for the initial UEFI target.
-   [ ] Ensure the live ISO boots into a usable environment and provides
    a clear path to launch the installer.
-   [ ] Avoid including unnecessary development packages or caches in
    the final image.
-   [ ] Keep the profile self-contained and buildable from a clean
    checkout.

Do not assume that the installed system's boot configuration can simply
be copied into the ISO. The live ISO and the installed target system
have different responsibilities.

**Acceptance criteria:**

-   `mkarchiso` can build an ISO from the repository's profile.
-   The ISO boots in a UEFI virtual machine.
-   The live environment can access the installer and its required
    files.
-   The ISO does not depend on files outside the repository.

## Phase 3 --- Integrate the installer with the live ISO

-   [ ] Determine how the existing installer expects to be invoked.
-   [ ] Identify which operations it performs and which it assumes have
    already been completed.
-   [ ] Adapt only the interface between the live ISO and the existing
    installer where necessary.
-   [ ] Ensure the installer receives the correct paths to its
    configuration and assets.
-   [ ] Ensure the installer clearly identifies target disks and
    requires deliberate confirmation before destructive disk operations.
-   [ ] Ensure failures are reported clearly and do not leave the user
    believing installation succeeded.
-   [ ] Ensure logs are available for troubleshooting.
-   [ ] Ensure the installer does not accidentally target the live ISO's
    own filesystem.
-   [ ] Document network requirements and what happens when downloads
    fail.
-   [ ] Keep the existing installation logic intact wherever possible.

**Important:** never test destructive installation operations against
the host machine. Use disposable virtual disks in a VM.

## Phase 4 --- Package and integrate the desktop

The existing desktop environment is the core product. Preserve its
design.

-   [ ] Include all Quickshell QML files and referenced assets.
-   [ ] Include the existing Hyprland Lua configuration and every
    imported module.
-   [ ] Include all runtime dependencies required by Quickshell and
    Hyprland.
-   [ ] Include required fonts and verify that they render correctly.
-   [ ] Include the intended text-based navigation and sidebar
    components.
-   [ ] Include the existing scripts and helper commands used by the
    desktop.
-   [ ] Verify startup order and avoid launching duplicate shell
    instances.
-   [ ] Verify that the desktop survives a Quickshell restart where
    practical.
-   [ ] Verify that missing optional applications do not crash the
    entire shell.
-   [ ] Verify that the display manager exposes the intended Hyprland
    session.
-   [ ] Verify that the default fish shell and Starship prompt work in
    both interactive terminals and the expected login environment.

Do not add icons, an application grid, a dock, or other conventional
desktop UI elements unless they already exist in the project. Do not
make aesthetic changes under the guise of integration.

## Phase 5 --- Applications and package availability

-   [ ] Declare the intended default applications in the package
    manifest or a clearly documented installation mechanism.
-   [ ] Verify the current availability and installation method of
    Obsidian and Zen Browser.
-   [ ] Prefer supported package sources and avoid unverified
    third-party repositories.
-   [ ] Check redistribution and licensing requirements before bundling
    application binaries.
-   [ ] Ensure optional applications are not hard dependencies of the
    desktop shell.
-   [ ] Document applications that require a separate download or manual
    setup.
-   [ ] Ensure the basic GNU command-line utilities are present.
-   [ ] Remove accidental dependencies on tools installed only for
    development.

Do not silently substitute applications or change the intended default
application set.

## Phase 6 --- Build and test

Testing must be performed in stages. Do not treat a successful build as
a successful distribution.

### Build checks

-   [ ] Build the ISO from a clean checkout.
-   [ ] Record the exact build command and required host dependencies.
-   [ ] Check build logs for missing files, unresolved packages, and
    warnings.
-   [ ] Verify that the output ISO exists and has a plausible size.
-   [ ] Verify the ISO's boot configuration and contents.

### Virtual machine checks

Use a disposable UEFI virtual machine with a blank virtual disk.

-   [ ] Boot the ISO.
-   [ ] Confirm the live environment starts.
-   [ ] Confirm networking works when available.
-   [ ] Confirm the installer launches.
-   [ ] Install to the virtual disk.
-   [ ] Reboot into the installed system.
-   [ ] Confirm systemd-boot starts the installed system.
-   [ ] Confirm ly presents the login screen.
-   [ ] Log in and confirm Hyprland starts.
-   [ ] Confirm Quickshell starts and the complete desktop is usable.
-   [ ] Confirm fish and Starship work.
-   [ ] Confirm the included applications launch.
-   [ ] Confirm audio, networking, and basic peripherals work where the
    VM supports them.
-   [ ] Check logs for failed services and repeated errors.
-   [ ] Test a fresh install again after fixing any blocking issue.

### Physical hardware checks

Only after VM installation works:

-   [ ] Test on non-critical hardware with a recoverable backup.
-   [ ] Check graphics drivers and display output.
-   [ ] Check Wi-Fi, Ethernet, Bluetooth, audio, and suspend/resume.
-   [ ] Check display scaling and multi-monitor behaviour where
    available.
-   [ ] Record hardware-specific problems and distinguish them from
    general installation failures.

Do not claim broad hardware compatibility based on one machine.

## Phase 7 --- Release preparation

-   [ ] Choose and document a distribution name and version.
-   [ ] Add a README explaining what the distribution is and what makes
    its desktop distinct.
-   [ ] Add installation instructions and clearly state the initial UEFI
    and Hyprland support scope.
-   [ ] Add a package list or package manifest.
-   [ ] Add build instructions that work from a clean Arch environment.
-   [ ] Add checksums for released ISO images.
-   [ ] Document known issues and hardware limitations.
-   [ ] Include licence and attribution notices for all redistributed
    components.
-   [ ] Explain the use of AI-assisted development honestly.
-   [ ] Provide a clear bug-reporting process.
-   [ ] Do not call the distribution stable until installation and
    first-boot testing have passed.

## Suggested repository structure

This is a target structure, not permission to move files blindly. Adapt
it to the existing repository and preserve working paths where possible.

``` text
project/
├── README.md
├── PLAN.md
├── LICENSE
├── archiso/
│   └── profile/
│       ├── packages.x86_64
│       ├── profiledef.sh
│       ├── pacman.conf
│       ├── airootfs/
│       └── efiboot/
├── installer/
│   ├── install.sh
│   └── ...
├── desktop/
│   ├── quickshell/
│   │   ├── ...
│   └── hyprland/
│       ├── ...
├── scripts/
└── docs/
```

## Definition of done

The first installable release is ready for testing when:

1.  The ISO builds from a clean checkout using documented commands.
2.  The ISO boots in a UEFI virtual machine.
3.  The installer can install the system onto a blank virtual disk.
4.  The installed system boots through systemd-boot.
5.  ly presents a working login screen.
6.  The user can log in and reach the existing Hyprland + Quickshell
    desktop.
7.  The desktop's existing text-and-sidebar interface works without an
    unintended redesign.
8.  fish, Starship, required GNU utilities, and the declared default
    applications are installed as intended.
9.  The installation does not rely on the developer's machine or
    undeclared files.
10. Known limitations, licences, and installation risks are documented.

## Agent workflow

Work through the phases in order.

At the start of each phase:

-   State what you found in the repository.
-   List the files you intend to create or modify.
-   Identify risks and assumptions.

After each phase:

-   Summarise changes.
-   List commands and tests actually run.
-   Report pass/fail results.
-   List unresolved issues.
-   Update this plan's checkboxes only when the relevant work has
    genuinely been completed and verified.

**Do not mark a task complete merely because code was generated.
Completion requires evidence from inspection, a successful command, or
an actual test appropriate to that task.**

Start with **Phase 0 --- Repository audit**. Do not jump straight into
generating an archiso profile.
