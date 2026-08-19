# SAP-1 SystemVerilog and Minecraft Redstone

This project contains a SystemVerilog simulation of the SAP-1 computer from
_Digital Computer Electronics_. The `computer` target can also synthesize the
design with [Veristone](https://github.com/benjaminwp18/veristone) into a
Minecraft Java Edition datapack.

## Generate the datapack

From this directory, install the required tools first:

- Verilator and Surfer for the HDL simulation
- Rust/Cargo for Veristone
- Yosys and Graphviz (Yosys is normally supplied by the OSS CAD Suite)
- GNU Make and Git

Run the HDL simulation and redstone synthesis with:

```sh
make -C computer sim
make -C computer redstone
```

The redstone target pins and builds a Veristone checkout, synthesizes
`computer/veristone_source.sv`, and writes the datapack to:

```text
build/veristone/res/logic_datapack/
```

A generated datapack snapshot is checked into
`minecraft/sap1_datapack/`. That directory is ready to copy to another
machine; Minecraft users do not need the HDL or Veristone toolchain merely to
install and run the snapshot.

The generated datapack contains:

- `data/logic/function/build.mcfunction` — places the synthesized circuit
- `data/logic/function/delete.mcfunction` — removes the generated area
- `data/logic/function/axes.mcfunction` — draws local reference axes
- `data/logic/structure/*.nbt` — the gate and DFF templates

The output uses Veristone's wireless routing mode, so it also places repeating
command blocks that relay signals between gates. This requires cheats or
operator permission in the target world.

## Import into a Minecraft world

The generated directory is a Java Edition datapack. Copy the directory itself
into the world's `datapacks` directory, keeping `pack.mcmeta` at the datapack
root. For example, on macOS:

```sh
cp -R build/veristone/res/logic_datapack \
  "$HOME/Library/Application Support/minecraft/saves/<WORLD NAME>/datapacks/sap1"
```

When using the checked-in snapshot, run the equivalent command from the repo
root:

```sh
cp -R minecraft/sap1_datapack \
  "$HOME/Library/Application Support/minecraft/saves/<WORLD NAME>/datapacks/sap1"
```

On Linux, the corresponding location is usually:

```text
~/.minecraft/saves/<WORLD NAME>/datapacks/
```

On Windows, it is usually:

```text
%APPDATA%\.minecraft\saves\<WORLD NAME>\datapacks\
```

The generated `pack.mcmeta` declares pack format 88. Use a Java Edition
version that supports that pack format and the `/place template` command. If
you copy the datapack while the world is open, run:

```text
/reload
/datapack list
```

The list should include the `sap1` datapack.

## Build and inspect the computer

Stand at the location where the circuit should begin, then run:

```text
/function logic:build
```

The function uses relative coordinates, so the command position is the circuit
origin. The synthesized SAP-1 is large; keep a substantial area available in
the positive X/Z directions and make sure the build area is loaded. The
generated function places the gate structures, signal lamps/targets, labels,
and wireless relay command blocks.

For local orientation axes, run:

```text
/function logic:axes
```

The generated circuit is the hardware netlist. It does not provide a separate
Minecraft assembler, clock UI, or program loader yet; those will need to be
added as SAP-1 peripherals or driven manually through the exposed signals.

## Removing a generated build

Only run this in a test world or after checking the command scope:

```text
/function logic:delete
```

Veristone's delete function clears blocks around every armor stand and then
kills all armor stands in the world. It is intentionally not safe for a world
that contains unrelated armor stands.

## Rebuilding after HDL changes

The generated datapack under `build/` is a build artifact and is ignored by
Git. The checked-in `minecraft/sap1_datapack/` is a portable snapshot. After
changing the HDL, regenerate the datapack and refresh that snapshot if the new
hardware should be distributed. In Minecraft, remove the previous generated
circuit before rebuilding to avoid leaving stale gates or relay command blocks
behind.
