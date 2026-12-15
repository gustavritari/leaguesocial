import json
import os
import requests

VERSION = "16.16.1"

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))

JSON_PATH = os.path.join(
    SCRIPT_DIR,
    "..",
    "champion.json",
)

OUTPUT_DIR = SCRIPT_DIR

BASE_URL = (
    f"https://ddragon.leagueoflegends.com/"
    f"cdn/{VERSION}/img/champion"
)


def main():
    with open(JSON_PATH, "r", encoding="utf-8") as file:
        champion_json = json.load(file)

    champions = champion_json["data"]

    print(f"Found {len(champions)} champions.")

    for champion in champions.values():
        champion_id = champion["id"]

        filename = f"{champion_id}.png"
        output_path = os.path.join(
            OUTPUT_DIR,
            filename,
        )

        # Don't download again if file already exists
        if os.path.exists(output_path):
            print(f"Skipping {champion_id} - already exists")
            continue

        image_url = (
            f"{BASE_URL}/{champion_id}.png"
        )

        print(f"Downloading {champion_id}...")

        response = requests.get(
            image_url,
            timeout=15,
        )

        if response.status_code == 200:
            with open(output_path, "wb") as file:
                file.write(response.content)

            print(f"Saved {filename}")

        else:
            print(
                f"Failed to download {champion_id}: "
                f"HTTP {response.status_code}"
            )

    print("\nFinished downloading champion images.")


if __name__ == "__main__":
    main()