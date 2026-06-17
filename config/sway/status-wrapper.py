#!/usr/bin/env python3
import json
import subprocess
import sys
import shutil
import threading

def get_screen_width():
    try:
        result = subprocess.run(
            ['swaymsg', '-t', 'get_outputs'],
            capture_output=True, text=True, timeout=2
        )
        for output in json.loads(result.stdout):
            if output.get('current_workspace'):
                return output['rect']['width']
    except Exception:
        pass
    term_cols = shutil.get_terminal_size((80, 24)).columns
    return term_cols * 10

def estimate_text_width(text):
    return len(text) * 7

screen_width = get_screen_width()

def handle_click(event):
    if event.get('name') in ('wireless', 'ethernet') and event.get('button') == 1:
        subprocess.Popen(['/usr/bin/alacritty', '--class', 'nmtui', '-e', '/usr/bin/nmtui'])

def read_clicks():
    try:
        sys.stdin.readline()
    except Exception:
        return
    while True:
        try:
            line = sys.stdin.readline()
            if not line:
                break
            line = line.strip()
            if not line:
                continue
            if line.startswith(','):
                line = line[1:]
            if line.endswith(']'):
                line = line[:-1]
            line = line.strip()
            if not line:
                continue
            event = json.loads(line)
            handle_click(event)
        except Exception:
            pass

threading.Thread(target=read_clicks, daemon=True).start()

proc = subprocess.Popen(
    ['i3status', '-c', '/home/roubs/.config/i3status/config'],
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
    text=True
)

first_line = True
for line in proc.stdout:
    line = line.rstrip('\n')
    if first_line:
        try:
            header = json.loads(line)
            header['click_events'] = True
            print(json.dumps(header))
        except Exception:
            print(line)
        first_line = False
    else:
        print(line)
    if line == '[':
        break

for line in proc.stdout:
    line = line.rstrip('\n')
    if line in ('[', ']'):
        print(line)
        continue

    needs_comma = False
    if line.endswith(','):
        line = line[:-1]
        needs_comma = True

    try:
        blocks = json.loads(line)
    except json.JSONDecodeError:
        print(line)
        continue

    time_block = None
    other_blocks = []
    total_other_width = 0
    for block in blocks:
        if block.get('name') == 'tztime':
            time_block = block
        else:
            other_blocks.append(block)
            total_other_width += estimate_text_width(block.get('full_text', ''))

    if time_block:
        time_block['align'] = 'center'
        clock_w = estimate_text_width(time_block.get('full_text', ''))
        ws_buttons = 150
        spacer_w = max(screen_width // 2 - ws_buttons - total_other_width - clock_w // 2, 10)
        spacer = {
            'full_text': '',
            'separator': False,
            'min_width': spacer_w,
        }
        new_blocks = other_blocks + [spacer, time_block]
    else:
        new_blocks = blocks

    sys.stdout.write(json.dumps(new_blocks) + (',' if needs_comma else '') + '\n')
    sys.stdout.flush()

proc.wait()
