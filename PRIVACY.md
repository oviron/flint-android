# Privacy

Flint sends nothing about you or your phone unless you agree to it. Two
kinds of data can be sent, and each has its own switch in
**Settings › Reports and statistics**. Flint asks about them once, after
the disclaimer. Until you answer, nothing is sent.

Only the official builds send anything: `io.github.oviron.flint`,
`io.github.oviron.flint.canary` and `io.github.oviron.flint.dev`. A build
under another package name has no reports and no statistics.

## Crash reports

A crash report is sent when Flint fails:

- an unhandled error in the app's Dart or Kotlin code;
- an app that stops responding (ANR);
- a native crash;
- a crash of the proxy core.

A report holds:

- the error, and where in Flint's code it happened (the stack trace);
- the app version and channel, and the Android version;
- the phone's maker and model, its CPU architecture and its locale;
- which of Flint's two processes failed (the app or the VPN service).

If you turn crash reports off, a crash is kept on the phone only (at most
five). The home screen then offers to send it once, to always send, or to
delete it.

## Usage statistics

Usage statistics are short events. Their values are fixed labels:

| Event | What it says |
|---|---|
| `app_open` | the app was opened; VPN or port-only mode; how many profiles there are, as a range (0, 1, 2–5, 6+) |
| `vpn_start` | a connection started or failed; the mode; the routing mode; the protocol type (for example `vless`); the network type (Wi-Fi, mobile, Ethernet); for a failure, its kind (for example `permission`, `timeout` or `tun`), never its text |
| `vpn_stop` | how many minutes the connection lasted; whether it was stopped or crashed |
| `route_check` | the result of the route check; the network type |
| `process_exit` | which process ended and the reason Android gives (for example low memory), with its memory use |

Every event also carries the app version, the Android version, the locale,
the phone model and a session number. The session number is random, made
when the app starts, and renewed after an hour of inactivity.

## Never sent

The following is never sent:

- your servers, subscription links, keys or passwords;
- profile, group or server names (unless you attach the log to a problem
  report yourself);
- the sites you open, or what you look up or browse;
- your IP address, Wi-Fi network names, or anything that identifies you or
  your phone (no advertising ID, Android ID or install ID).

Error texts and a problem report's log are cleaned before sending. Links,
IP addresses, host names, UUIDs, e-mail addresses, the values of fields
such as `password` or `uuid`, and long key-like strings are replaced with
placeholders such as `<host>`.

## Location

Flint asks for location access only when you add a network rule that
matches a Wi-Fi network by its name: Android shows the name of the
connected Wi-Fi only to apps with location access, and while Flint is
closed only with access all the time. A refusal leaves such rules unable
to tell networks apart; nothing else changes. Rules for any Wi-Fi, mobile
data or Ethernet need no location access.

Flint reads the Wi-Fi name and nothing else with it: not where you are.
The name stays on the phone and is used only to pick the profile your
rule names.


**Settings › Reports and statistics › Report a problem** sends your text to
the developers straight away. The app's log goes with it only if you turn
that on: it is off by default, because the log can name your servers and
groups. Addresses, links and keys are removed from it as from any other
text.

## Where it goes and how long it is kept

Reports and statistics go over HTTPS only to servers the Flint developers
run themselves:

- crash reports: [Bugsink](https://www.bugsink.com) at
  `flint-errors.mooo.com`;
- statistics: [Aptabase](https://aptabase.com) at `flint-stats.mooo.com`.

No third party receives them. While either switch is on, Flint also
reads, at most once a day, the list of these addresses from its own GitHub
repository (`telemetry/endpoints.json`); that request carries nothing about
you. The list can move reporting to another address or stop it for every
installed copy. The servers do not store the sender's IP
address. The statistics server uses the address once, when an event
arrives, to find its country and region, and then discards it.

How long data is kept:

- crash reports: at most 120 days, and at most 5,000 per app;
- statistics: at most 180 days.

On the phone, unsent reports and events wait in the app's private storage:

- at most 50 reports;
- at most 500 statistics events, none older than 23 hours.

**Delete unsent** removes them. Turning a switch off also drops what is
waiting.
