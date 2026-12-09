import argparse
import json
from pathlib import Path
from tempfile import NamedTemporaryFile

from aocd.models import Puzzle


def main():
    parser = argparse.ArgumentParser(description="Download local Advent of Code test fixtures.")
    parser.add_argument("year", type=int)
    parser.add_argument("day", type=int, choices=range(1, 26), metavar="DAY")
    args = parser.parse_args()

    examples = Puzzle(year=args.year, day=args.day).examples
    if not examples:
        parser.exit(1, f"No examples found for {args.year} Day {args.day:02d}.\n")

    fixtures = []
    for index, example in enumerate(examples, start=1):
        answers = {"a": example.answer_a, "b": example.answer_b}
        missing = [part.upper() for part, answer in answers.items() if answer is None]
        if missing:
            print(f"Example {index} has no extracted answer for part {', '.join(missing)}.")
        fixtures.append({
            "input": example.input_data,
            "answers": {part: answer for part, answer in answers.items() if answer is not None},
        })

    directory = Path(__file__).resolve().parents[1] / "examples" / str(args.year)
    directory.mkdir(parents=True, exist_ok=True)
    destination = directory / f"day{args.day:02d}.json"
    with NamedTemporaryFile(mode="w", encoding="utf-8", dir=directory, delete_on_close=False) as file:
        json.dump(fixtures, file, indent=2)
        file.write("\n")
        file.close()
        Path(file.name).replace(destination)
    print(f"Saved {len(fixtures)} example(s) to {destination}")


if __name__ == "__main__":
    main()
