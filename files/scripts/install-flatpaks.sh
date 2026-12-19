#!/usr/bin/env bash
#
# install-flatpaks.sh — one-shot Flatpak app setup.
# Run ONCE per machine after switching to the bluedev image; not on updates.
#
# The image guarantees the flatpak runtime (Fedora Silverblue base); official
# images don't preconfigure Flathub, so this script adds the remote and
# installs the app list — once per machine, not on every update.
# Installed apps then self-update on the host via `flatpak update` (or DMS),
# independent of image rebuilds.

set -oue pipefail

APPS=(
    "app.drey.Warp"
    "com.brave.Browser"
    "com.github.IsmaelMartinez.teams_for_linux"
    "com.github.junrrein.PDFSlicer"
    "com.github.tchx84.Flatseal"
    "com.lynnmichaelmartin.TimeTracker"
    "com.obsproject.Studio"
    "com.rustdesk.RustDesk"
    "com.spotify.Client"
    "com.teamspeak.TeamSpeak3"
    "com.usebruno.Bruno"
    "com.vscodium.codium"
    "eu.betterbird.Betterbird"
    "im.riot.Riot"
    "io.dbeaver.DBeaverCommunity"
    "io.github.dvlv.boxbuddyrs"
    "io.github.kolunmi.Bazaar"
    "io.github.linx_systems.ClamUI"
    "io.github.swordpuffin.rewaita"
    "io.podman_desktop.PodmanDesktop"
    "net.cozic.joplin_desktop"
    "one.ablaze.floorp"
    "org.darktable.Darktable"
    "org.fedoraproject.MediaWriter"
    "org.filezillaproject.Filezilla"
    "org.fontforge.FontForge"
    "org.sig.Piper"
    "org.gimp.GIMP.HEIC"
    "org.gnome.World.PikaBackup"
    "org.gnome.gitlab.somas.Apostrophe"
    "org.gnome.seahorse.Application"
    "org.inkscape.Inkscape"
    "org.libreoffice.LibreOffice"
    "org.localsend.localsend_app"
    "org.openshot.OpenShot"
    "org.signal.Signal"
    "org.telegram.desktop"
    "org.videolan.VLC"
)

# Official Silverblue ships without a Flathub remote; this adds it.
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

flatpak install -y flathub "${APPS[@]}"

echo "Flatpaks installed: ${APPS[*]}"
echo "Update later with:  flatpak update"