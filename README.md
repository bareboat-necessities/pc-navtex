/*******************************************/

  PC NAVTEX
 
/*******************************************/


The program PC NAVTEX works together with 
the NAVTEX receiver "PC NAVTEX USB" from NASA.

You can download, read and store messages received by 
this device.

PC NAVTEX ist tested under Linux systems, on PC 
and on Raspberry Pi 3B+. 

Other platforms possible too. The program is written 
using the Qt framework. There no platform specific 
features used. So, a port to Windows should be able 
without any changes.

## Debian packages

GitHub Releases provides `pc-navtex` for Debian Bookworm and Trixie on
amd64, arm64 and armhf, with a matching `pc-navtex-src` package for each
suite. See the [releases](https://github.com/bareboat-necessities/pc-navtex/releases)
for the appropriate Debian build.

The application defaults to `/dev/navtex`. Set the receiver's serial device
in Preferences if it uses a different path. The optional udev rule in
`udev/` is intended for installations that use a dedicated `/dev/navtex`
alias.
