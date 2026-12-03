# OMEC

**O**pen **M**odular **E**ngineering **C**omponents — a parametric OpenSCAD
grid-bar part. Set `base_cols`/`base_rows` for the plate, and `left_rows`/
`right_rows` for the chamfered side wings. Holes are M4 clearance on a 10 mm
grid.

## Sample sets

Each GIF is a turntable render of one parameter set (random light part color).

| | | |
|---|---|---|
| **stick** `cols=3`<br>![](docs/stick-3.gif) | **stick** `cols=5`<br>![](docs/stick-5.gif) | **stick** `cols=6`<br>![](docs/stick-6.gif) |
| **stick** `cols=7`<br>![](docs/stick-7.gif) | **stick** `cols=9`<br>![](docs/stick-9.gif) | **plate** `cols=5 rows=2`<br>![](docs/plate-5x2.gif) |
| **U-bar** `cols=3 L=1 R=1`<br>![](docs/u-bar-3.gif) | **U-bar** `cols=5 L=1 R=1`<br>![](docs/u-bar-5.gif) | **U-bar** `cols=5 rows=10 L=1 R=1`<br>![](docs/u-bar-5x10.gif) |
| **square ends** `cols=5`<br>![](docs/square-ends-5.gif) | **L-bar** `cols=2 L=1`<br>![](docs/l-bar-2.gif) | |

## Build

```sh
openscad -o omec.stl omec.scad                 # default stick
openscad -o u_bar.stl -D base_cols=5 -D left_rows=3 -D right_rows=3 omec.scad
```

## Tests

`tests/run_tests.sh` renders a matrix of parameter sets and checks each yields a
non-empty manifold STL; it also feeds bad params (e.g. `base_cols=1`) and checks
the source `assert()` guards reject them.

```sh
./tests/run_tests.sh
```

## License

MIT License — OSI-approved open source. See [LICENSE](LICENSE) for full terms.

Free to use, copy, modify, and sell, including commercially. The only
condition: keep the copyright notice and license text in copies (credit to Toan).
