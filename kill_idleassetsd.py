import subprocess
import time

PROCESS_NAME = "idleassetsd"

while True:
    try:
        result = subprocess.run(
            ["pgrep", PROCESS_NAME],
            capture_output=True,
            text=True
        )

        if result.stdout.strip():
            pids = result.stdout.strip().split("\n")
            for pid in pids:
                subprocess.run(["kill", "-9", pid])
                print(f"killed {PROCESS_NAME} pid={pid}")

    except Exception as e:
        print("error:", e)

    time.sleep(0.5)
