# rmob-verify

Checks reset mobility tablebases made by [rmobTB](https://github.com/windfishballad/rmobTB). For every position of the files found, and for every accrual from -125 to 125, it generates all the legal moves, probes every resulting position, and checks that the probed value is the one of the best move.

It uses `rmobprobe.c` from [rmobProbe](https://github.com/windfishballad/rmobProbe) to read the files, and the main move generator (`generate`) and the position index of rmobTB. The solver itself is not used.

## Build

    make

Both projects are expected next to this one. Otherwise use `make RMOBTB=... RMOBPROBE=...`. It needs clang 18, liblzma and libnuma.

All the decompressed blocks of distances and extra data needed by a table are kept in memory while it is being verified, as this is much faster. If they don't fit, build with a limited cache, for instance `make CACHE_MB=65536`.

## Use

    ./rmob-verify                          all the tables, in the default folders of rmobTB
    ./rmob-verify -p rMob:dto:xtra         other folders
    ./rmob-verify -t 64 -e 5 KRvKN KNvK    64 threads, 5 errors printed for each table, only these tables
    ./rmob-verify -s                       scores only

`-p` can also be set with the `RMOB_PATH` environment variable.

A table needs its `.rmob` and `.xtra` files. Without the `.dto` file, only scores are checked. The tables reached by captures and promotions are needed too.

| Result | Meaning |
|---|---|
| `OK` | everything is consistent |
| `SCORES OK, WRONG DISTANCES` | all the scores are consistent, some distances (dto) are not |
| `WRONG SCORES` | some scores are not the ones of the best move, or could not be read |
| `INCOMPLETE` | no error found, but some values could not be checked as the table after a move is missing |
| `NOT CHECKED` | the table, or its `.rmob` or `.xtra` file, is missing |

The exit status is 0 if everything is right, 1 if there is any error, 2 if something could not be checked.

## What it proves

- A reported error is a real inconsistency between a position and its moves.
- With both scores and distances right, a table is right, given its smaller tables: distances decrease along the best line, so that values can't rely on each other in circles.
- With only the scores right, this is not excluded: a group of positions could be wrong together and still be consistent.
- A mistake in `generate`, `makeMove`, or the position index, which are shared with the generator, may not be seen.
- En passant is only covered for positions reached after a double pawn push, as the tables don't contain en passant rights.

## Distances

The distance (dto) counts the moves of the side which benefits from the outcome, over the whole line. If nobody makes progress, the accrual stands. So the side for which the score is better than the accrual wants the shortest distance, and the other side the longest one. This can change along the line: after a reset, or when a side concedes more than before. If the score is the accrual itself, the distance is 0.

The side in a hurry is not always the one which benefits. In `8/8/8/8/8/8/8/k2NK3 w`, if white has already conceded G1, it can force the capture of its knight and concede only G5.5. White wants it to be short.
