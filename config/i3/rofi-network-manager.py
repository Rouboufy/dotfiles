#!/usr/bin/env python3
import json
import subprocess
import sys
import time

def send_notification(summary, body):
    try:
        subprocess.run(['notify-send', '-u', 'normal', '-a', 'Network Manager', summary, body])
    except Exception:
        pass

def get_ip_address(device):
    try:
        res = subprocess.run(['nmcli', '-t', '-f', 'IP4.ADDRESS', 'device', 'show', device], capture_output=True, text=True)
        for line in res.stdout.splitlines():
            if line.startswith('IP4.ADDRESS'):
                parts = line.split(':', 1)
                if len(parts) == 2:
                    return parts[1].split('/')[0]
    except Exception:
        pass
    return None

def is_wifi_enabled():
    try:
        res = subprocess.run(['nmcli', 'radio', 'wifi'], capture_output=True, text=True)
        return res.stdout.strip() == 'enabled'
    except Exception:
        return False

def get_active_connections():
    active_wifi = None
    active_eth = None
    try:
        res = subprocess.run(['nmcli', '-t', '-f', 'TYPE,NAME,DEVICE', 'connection', 'show', '--active'], capture_output=True, text=True)
        for line in res.stdout.splitlines():
            parts = line.split(':')
            if len(parts) >= 3:
                conn_type, name, dev = parts[0], parts[1], parts[2]
                if 'wireless' in conn_type:
                    active_wifi = {'ssid': name, 'device': dev}
                elif 'ethernet' in conn_type:
                    active_eth = {'name': name, 'device': dev}
    except Exception:
        pass
    return active_wifi, active_eth

def parse_wifi_line(line):
    # nmcli escapes ':' with '\:' in terse mode
    placeholder = "___COLON___"
    line_replaced = line.replace(r"\:", placeholder)
    parts = line_replaced.split(":")
    parts = [p.replace(placeholder, ":") for p in parts]
    if len(parts) >= 4:
        ssid, security, bars, active = parts[0], parts[1], parts[2], parts[3]
        return {
            'ssid': ssid,
            'security': security,
            'bars': bars,
            'active': active.lower() == 'yes'
        }
    return None

def get_wifi_list():
    try:
        res = subprocess.run(['nmcli', '-t', '-f', 'SSID,SECURITY,BARS,ACTIVE', 'device', 'wifi', 'list'], capture_output=True, text=True)
        if res.returncode != 0:
            return []
        
        parsed_list = []
        for line in res.stdout.splitlines():
            parsed = parse_wifi_line(line)
            if parsed and parsed['ssid']:
                parsed_list.append(parsed)
                
        seen_ssids = {}
        for parsed in parsed_list:
            ssid = parsed['ssid']
            if parsed['active']:
                seen_ssids[ssid] = parsed
            elif ssid not in seen_ssids:
                seen_ssids[ssid] = parsed
                
        result = list(seen_ssids.values())
        result.sort(key=lambda x: not x['active'])
        return result
    except Exception:
        return []

def format_security(sec):
    if not sec or sec == '--':
        return 'Open'
    return sec

def connect_to_wifi(ssid, security):
    send_notification("Connecting...", f"Attempting to connect to {ssid}")
    
    # Try connecting without password first
    res = subprocess.run(['nmcli', '--timeout', '15', 'device', 'wifi', 'connect', ssid], capture_output=True, text=True)
    if res.returncode == 0:
        send_notification("Connected", f"Successfully connected to {ssid}")
        return True
    
    if security and security != 'Open':
        time.sleep(0.2)
        rofi_cmd = [
            'rofi', '-dmenu',
            '-p', 'Password',
            '-password',
            '-mesg', f"Enter password for Wi-Fi network: <b>{ssid}</b>",
            '-lines', '0'
        ]
        pass_res = subprocess.run(rofi_cmd, input='', capture_output=True, text=True)
        password = pass_res.stdout.strip()
        if not password:
            send_notification("Cancelled", "Connection cancelled")
            return False
            
        send_notification("Connecting...", f"Connecting to {ssid} with password...")
        res = subprocess.run(['nmcli', '--timeout', '15', 'device', 'wifi', 'connect', ssid, 'password', password], capture_output=True, text=True)
        if res.returncode == 0:
            send_notification("Connected", f"Successfully connected to {ssid}")
            return True
        else:
            error_msg = res.stderr.strip() or res.stdout.strip() or "Unknown error"
            send_notification("Connection Failed", f"Could not connect to {ssid}:\n{error_msg}")
            return False
    else:
        error_msg = res.stderr.strip() or res.stdout.strip() or "Unknown error"
        send_notification("Connection Failed", f"Could not connect to {ssid}:\n{error_msg}")
        return False

def main():
    while True:
        wifi_enabled = is_wifi_enabled()
        active_wifi, active_eth = get_active_connections()
        
        wifi_ip = get_ip_address(active_wifi['device']) if active_wifi else None
        eth_ip = get_ip_address(active_eth['device']) if active_eth else None
        
        status_lines = [
            "<b>Network Status</b>",
            f"• Ethernet: <span color='#7ec97e'>Connected</span> to {active_eth['name']} ({eth_ip})" if active_eth else "• Ethernet: <span color='#f16e65'>Disconnected</span>"
        ]
        if wifi_enabled:
            if active_wifi:
                status_lines.append(f"• Wi-Fi: <span color='#7ec97e'>Connected</span> to {active_wifi['ssid']} ({wifi_ip})")
            else:
                status_lines.append("• Wi-Fi: <span color='#ef934d'>Disconnected</span>")
        else:
            status_lines.append("• Wi-Fi: <span color='#f16e65'>Disabled</span>")
            
        mesg_content = "\n".join(status_lines)
        
        options = []
        actions = {}
        
        if wifi_enabled:
            options.append("🔌 Disable Wi-Fi")
            actions["🔌 Disable Wi-Fi"] = ('toggle_wifi', False)
            if active_wifi:
                options.append("❌ Disconnect from Wi-Fi")
                actions["❌ Disconnect from Wi-Fi"] = ('disconnect_wifi', active_wifi['device'])
            options.append("🔄 Scan / Refresh Networks")
            actions["🔄 Scan / Refresh Networks"] = ('scan', None)
        else:
            options.append("🔌 Enable Wi-Fi")
            actions["🔌 Enable Wi-Fi"] = ('toggle_wifi', True)
            
        if wifi_enabled:
            wifi_list = get_wifi_list()
            if wifi_list:
                options.append("--- Wi-Fi Networks ---")
                actions["--- Wi-Fi Networks ---"] = ('nop', None)
                for ap in wifi_list:
                    ssid = ap['ssid']
                    sec = format_security(ap['security'])
                    bars = ap['bars']
                    
                    if ap['active']:
                        display_str = f"⭐ {ssid:<30}  [{sec:<10}]  {bars}"
                    else:
                        display_str = f"   {ssid:<30}  [{sec:<10}]  {bars}"
                    options.append(display_str)
                    actions[display_str] = ('connect', ap)
            else:
                options.append("No Wi-Fi networks found")
                actions["No Wi-Fi networks found"] = ('nop', None)
                
        rofi_input = "\n".join(options)
        rofi_cmd = [
            'rofi', '-dmenu',
            '-p', 'Network',
            '-mesg', mesg_content,
            '-i',
            '-markup-rows'
        ]
        
        res = subprocess.run(rofi_cmd, input=rofi_input, capture_output=True, text=True)
        
        if res.returncode != 0:
            break
            
        selected = res.stdout.strip()
        if not selected:
            break
            
        action_type, val = actions.get(selected, ('nop', None))
        
        if action_type == 'nop':
            continue
        elif action_type == 'toggle_wifi':
            enable = val
            state_str = "on" if enable else "off"
            subprocess.run(['nmcli', 'radio', 'wifi', state_str])
            send_notification("Wi-Fi Status", f"Wi-Fi has been turned {state_str}")
        elif action_type == 'disconnect_wifi':
            dev = val
            subprocess.run(['nmcli', 'device', 'disconnect', dev])
            send_notification("Wi-Fi Status", "Disconnected from Wi-Fi")
        elif action_type == 'scan':
            send_notification("Wi-Fi Status", "Scanning for networks...")
            subprocess.run(['nmcli', 'device', 'wifi', 'rescan'])
        elif action_type == 'connect':
            ap = val
            success = connect_to_wifi(ap['ssid'], ap['security'])
            if success:
                break

if __name__ == '__main__':
    main()
