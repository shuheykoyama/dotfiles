function lip --description 'Print the IPv4 address of the default network interface'
    set -l interface (route -n get default 2>/dev/null | string match -rg 'interface: (\S+)')
    if test -z "$interface"
        echo "lip: no default route" >&2
        return 1
    end
    # ifconfig also covers VPN (utun) interfaces, which `ipconfig getifaddr` does not.
    ifconfig $interface | string match -rg '^\s*inet (\S+)'
end
