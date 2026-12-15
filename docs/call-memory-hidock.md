# HiDock auto-import on the Linux laptop

**No NFS mount is required.** The importer reads completed recordings from the HiDock over USB and stages them on the laptop. The Call Memory tray uploads staged audio to the Speakr API. Speakr queues transcription on the homelab GPU. If the laptop is offline, the audio can still be imported and delivery retries when Speakr is reachable. Import leaves originals on the HiDock unless verified cleanup is enabled.

## Enable auto-import on an installed laptop

1. Open the Call Memory tray menu → **Imports → HiDock and watch setup…**. If the wizard asks for a shared folder, go back to its welcome screen, choose **Skip setup**, then **Go to settings**. Leave the shared folder blank.
2. Under **HiDock devices**, choose **Allow access** if offered. Beside USB access, choose **Enable automatic import**. This starts the importer now and at login. A connected dock can start importing existing recordings immediately. If the importer already runs and starts at login, the page shows its status instead.
3. Under **Speakr**, turn on **Use Speakr**. This laptop uses `192.168.1.104:8899` on the home network. Save the address. If a token is not already saved, create one in **Speakr → Account → API**, paste it into **API token**, and choose **Connect**. Keep the token out of dotfiles.
4. Reconnect the dock over a USB data cable. Repeat for each H1 Lite or P1 Mini and check that **Import automatically** is on for its serial number. It defaults to on.

For an older app without the button, run `systemctl --user enable --now com.call-memory.import.service com.call-memory.tray.service` as your desktop user. If the units do not exist, use a permanent checkout of [call-memory](https://github.com/open-horizon-labs/call-memory) and run `python3 scripts/install_linux.py` from it as your desktop user after installing its Linux prerequisites. The installer embeds that checkout's absolute path in the units. On this laptop the existing units run from `~/Projects/call-memory`. The developer checkout is `~/src/open-horizon-labs/call-memory`. Keep the former in place while those units reference it.

## Verify with one completed recording

Connect the dock after ending a short recording. Both services should report `active` and the importer journal should show the device scan. **Imports → Check HiDock Now** requests a scan while docked.

```sh
systemctl --user is-active com.call-memory.import.service com.call-memory.tray.service
journalctl --user -u com.call-memory.import.service -n 40 --no-pager
root="${CALL_MEMORY_ROOT:-${XDG_DATA_HOME:-$HOME/.local/share}/call-memory}"
find "$root/incoming" -type f \( -name '*.manifest.json' -o -name '*.sent.json' -o -name '*.failed.json' \)
cat "$root/state/sync.json"
```

A new manifest under `incoming/` confirms USB import. Its matching `.sent.json` records Speakr's acceptance. Open that recording in Speakr to check transcription. If there is no manifest, check the importer, USB access and the device switch. If there is a manifest without a receipt, check the tray, Speakr address, network and token. A `.failed.json` records a rejected upload. A healthy tray heartbeat with zero uploads alone does not prove a dock was imported.

## Why the setup screen mentions a mount

The older client copied files into a writable NAS folder for a worker to discover. The homelab still has a compatibility scan for clients that write to that folder. The current [homelab deployment](https://github.com/open-horizon-labs/homelab-infra/blob/f883c6d45ebbdeecda114fe11f5b84854aff739d/inference/call-memory/README.md) accepts uploads directly. A read-only mount is useful for browsing reviewed transcript exports. With a writable, marked share configured, the [client](https://github.com/open-horizon-labs/call-memory/blob/6ae779d2ae06739ab93fac94756814278f7b6467/src/call_memory/outbox.py) can also archive a copy after Speakr accepts it. Neither feature is required for delivery.

The [home-infra object storage notes](https://github.com/muness/home-infra/blob/main/docs/object-storage.md) describe the migration of the older call-memory recordings bucket. There are no S3 credentials or NAS mounts to configure for the USB-to-Speakr path.

## Verified cleanup on this laptop

The local importer checks past and future HiDock recordings when `verified-dock-cleanup.json` at the runtime root contains `{"delete_after_speakr_readback":true}`. Remove that file or set the value to false to stop automatic removal. No NAS mount is required.

After successful import, the importer uses the Speakr receipt ID to download the audio again. Speakr can prepend metadata. The importer requires a byte range that reproduces the entire original file at its recorded size and SHA-256. It checks the connected dock serial, current filename, signature and size again, and always skips the active recording. Failed checks leave the original in place. Files awaiting upload are checked on a later scan.

Look beside the local manifest for `.dock-cleanup.json`. It records the Speakr download URL, original byte offset, size and SHA-256. A `removed_at` timestamp means the importer listed the dock again and confirmed the file was gone. To recover the exact original, download that URL with your Speakr credential, take the recorded number of bytes starting at the zero-based offset, and check their SHA-256. Speakr's copy must be retained after dock cleanup.
