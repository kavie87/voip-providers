# Provider notes

This list is designed for the Technicolor Telephony dropdown, not a comprehensive provisioning system. The default remote SIP port is 5060; where the original documentation did not specify a port, this is a device default, not a verified provider setting. DNS and live registration have not been tested. Existing state-based iiNet and Westnet presets are retained. Westnet, MyNetFone, Engin, FaktorTel, PennyTel, Dodo/iPrimus, Simtex and TPG legacy records are historical; TPG BizPhone SA/WA and Vocus Hosted Voice are community-reported. The existing 2talk Australia hostname remains unverified.

## Key sources

- [AlloyVoice 3CX guide](https://www.alloyvoice.com.au/Files/AlloyVoice-3CX-Configuration-Guide-v1.pdf) — alternate proxy sbc03.alloyvoice.com.au is documented in its [Epygi guide](https://alloyvoice.com.au/Files/AlloyVoice-Epygi-PBX-Setup.pdf).
- [Beagle](https://www.beagle.com.au/support/guides/voip/)
- [Bendigo Telco BT](https://bendigotelco.com.au/bt-sip-tp-link-vr600v) and [BBT](https://bendigotelco.com.au/bbt-sip-tp-link-vr600v) — BBT needs the correct regional outbound proxy; select it manually: NSW/ACT nsw-sbc.ssaas.aapt.com.au, QLD qld-sbc.ssaas.aapt.com.au, VIC/TAS/SA/NT vic-sbc.ssaas.aapt.com.au, WA wa-sbc.ssaas.aapt.com.au.
- [Commander SIP product guide](https://prod.commander.com.au/sites/default/files/2022-02/Commander_sip_product_guide_Aug22.pdf) — confirm the assigned outbound proxy.
- [Crazytel alternate port](https://knowledge.crazytel.com.au/en/knowledgebase/article/how-to-get-voip-working-on-a-4g5g-internet-connection-successfully-with-crazytel)
- [FreeCall](https://www.freecall.net.au/setup.php)
- [SIPcity generic](https://sipcity.com.au/help/registration-peering-explained/) and [3CX](https://sipcity.com.au/help/3cx-configuration-sipcity/)
- [Siptalk status](https://status.siptalk.com.au/) and [device setup](https://www.siptalk.com.au/kb/devices/softphones-zoiper-registration/) — use assigned server.
- [VoIPline registration servers](https://www.voipline.net.au/knowledge-base/article/360001084436) — use the assigned server and port (7060 or 7069); not a guaranteed universal login.
- [Vonex migration](https://vonexdirect.kayako.com/article/255-sip-trunks)
- [Telnyx SIP information](https://sip.telnyx.com/)
- [iiNet settings](https://help.iinet.net.au/netphone-voip-settings) — requires the appropriate authentication domain; NBN Phone may not support BYO.
- [TPG legacy](https://files.dlink.com.au/products/dva-g3670b/REV_C/SetupGuides/DVA-G3670B_TPG_VoIP_Setup.pdf)
- [Dodo legacy](https://forums.whirlpool.net.au/archive/2491053)

## Not safe to auto-populate

Comms Group, Athena Networks, Atom Telecom, Binary Elements, Buroserv, CommsChannel, Coretel, Expert IT & Telco, Future Broadband, Hosted Network, Lightwire Business, More Telecom, Optus, Ozetel, Planet Ozi, Tangerine, Telstra residential and generic Vonex have no confirmed universal registrar here. Use Custom and obtain service settings. Telstra SIP Connect and the regional Crazytel/Breeze SBCs are not standalone registrars; Summit private voice requires the private network. Dodo Sydney is a reported SBC, not a confirmed registrar. Simtex TCP-only East/West variants (siptcpeast.simtex.com.au / siptcp.simtex.com.au, reported port 5062) require manual transport configuration; TLS-only variants are not automatically configured.

The old Vonex/MyNetPhone duplicate is represented by MyNetFone. The generic VoIPline and AlloyVoice placeholders have been replaced by usable, documented service presets. Unverified placeholder strings are not valid SIP hostnames and are excluded.

## Firmware and port behaviour

Changing a preset sets primary/secondary registrar and proxy ports. It does not change the modem's local SIP port or transport. A primary proxy is changed only where the preset explicitly specifies one; otherwise check the existing proxy, realm and domain manually. AGL/Aussie Broadband proxy settings may vary by hardware. The optional subscription notifier mapping is attempted only if it exists; confirm with `uci show mmpbxrvsipnet` on the target firmware. Test incoming/outgoing calls and voicemail after applying changes. No physical modem has been tested.
