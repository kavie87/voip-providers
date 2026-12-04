# VoIP providers

This adds a short provider dropdown to the Telephony page on a rooted Technicolor modem running [tch-gui-unhide](https://github.com/seud0nym/tch-gui-unhide).

Open **Telephony**, then **Global**. The list shows the provider name. Choosing a provider fills in the name and registrar. **Custom** clears both. Save writes the change. The first click on Edit stays on this card.

Usernames and passwords stay on the Phone Numbers tab. This list only stores the display name and the SIP server.

## Install

SSH in as root. The modem needs internet access.

```sh
curl -skL https://raw.githubusercontent.com/kavie87/voip-providers/main/install | sh
```

Run that same command again after the list changes. A later `tch-gui-unhide` run puts the dropdown back.

## Add a provider

Copy this block, paste it at the bottom of [providers](providers), and fill it in. Leave a blank line between providers.

```
name:
registrar:
```

Filled in, it looks like this:

```
name: Mate
registrar: sip.matenbn.com.au
```

`name` is the word in the dropdown. `registrar` is the SIP server.

Save the file on GitHub, then run the install command on the modem again.
