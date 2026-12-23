# VoIP providers

This adds a short provider dropdown to the Telephony page on a rooted Technicolor modem running [tch-gui-unhide](https://github.com/seud0nym/tch-gui-unhide).

Open **Telephony**, then **Global**. The list shows the provider name. Choosing a provider fills in its name, registrar and remote SIP port. A documented primary proxy is also applied when supplied. **Custom** clears the name and registrar when leaving a recognised preset; manually configured services are otherwise preserved. Save writes the change. The first click on Edit stays on this card.

Usernames and passwords stay on the Phone Numbers tab. This list stores the display name, SIP server and optional remote port and primary proxy. It does not change the local SIP port, transport, credentials, domain or realm.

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
name: VoIPline Telecom (7060)
registrar: sipmreg.au.voipcloud.online
port: 7060
```

`name` is the word in the dropdown. `registrar` is the SIP server. `port` is optional (defaults to 5060); `proxy` is optional and only overrides the primary proxy if supplied. Invalid ports are excluded. On changing presets, both registrar and both proxy ports are set to the selected remote port. The subscription notifier port is updated only if its Transformer mapping can be read. See [provider notes](PROVIDER-NOTES.md) before using an account-assigned or legacy entry.

Save the file on GitHub, then run the install command on the modem again.
