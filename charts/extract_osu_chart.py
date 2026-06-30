from osupyparser import OsuFile
import argparse
import os
import zipfile
import re
from pathlib import Path
import json
from json.encoder import JSONEncoder

TEMP_DIR = '.\\.tmp'
ZIP_FILE_PATTERN = re.compile(r'.*(\.osz|\.zip)$', re.RegexFlag.IGNORECASE)
OSU_FILE_PATTERN = re.compile(r'.*\.osu$', re.RegexFlag.IGNORECASE)


def safe_int(val, default=0):
    try:
        return int(val)
    except (ValueError, TypeError):
        return default


def main():
    parser = argparse.ArgumentParser(
        description='extract OSU chart file and convert to the chart file use by simple-mug')
    parser.add_argument('filename')

    args = parser.parse_args()

    osu_filename = args.filename
    if ZIP_FILE_PATTERN.fullmatch(args.filename):
        os.makedirs(TEMP_DIR, exist_ok=True)

        with zipfile.ZipFile(args.filename, 'r') as zip_ref:
            zip_ref.extractall(TEMP_DIR)

        osu_files = [f for f in os.listdir(
            TEMP_DIR) if OSU_FILE_PATTERN.fullmatch(f)]

        temp_full_path = Path(TEMP_DIR).absolute()
        if len(osu_files) == 1:
            osu_filename = os.path.join(TEMP_DIR, osu_files[0])
        elif len(osu_files) == 0:
            print("Cannot find .osu file in", temp_full_path)
            return
        else:
            print("Multiple .osu found in", temp_full_path, "please choose one:")
            for i, path in enumerate(osu_files):
                print(i, ":", path)
            user_str = input("choose a .osu file (0 by default): ")
            selected_i = safe_int(user_str)
            osu_filename = os.path.join(TEMP_DIR, osu_files[selected_i])

    print('loading osu file:', osu_filename)

    osu_file = OsuFile(osu_filename)

    osu_file.parse_file()


    output = {}

    output['audio_filename'] = osu_file.audio_filename
    output['title'] = osu_file.title_unicode
    output['artist'] = osu_file.artist_unicode
    output['background_file'] = osu_file.background_file
    output['bpm'] = osu_file.bpm
    col_count = output['col_count'] = int(osu_file.cs)

    print(json.dumps(output, indent=4))
    print('note count:',len(osu_file.hit_objects))

    output['hit_notes'] = [
        {
            "ts": o.start_time,
            "col": int(o.pos.x * col_count / 512)
        }
        for o in osu_file.hit_objects
    ]

    output_filename = osu_filename[:-3]+'json'
    print('converted .osu file to', output_filename)
    with open(output_filename, 'w') as out_file:
        json.dump(output, out_file)

if __name__ == '__main__':
    main()
