import qs.Commons
import qs.Widgets
import qs.Services

Pill {
  icon: Vpn.current === "off" ? "shield-off" : "shield-lock"
  label: Vpn.switching ? "..." : Vpn.current
  textColor: Vpn.current === "off" ? Theme.fgDim : Theme.fg

  onClicked: Vpn.toggle()
}
