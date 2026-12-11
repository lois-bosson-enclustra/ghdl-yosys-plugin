#!/bin/sh

topdir=../..
. $topdir/testenv.sh

# Check that the wire named $1 is an alias of $2 in the verilog output.
check_alias ()
{
    grep -q "^ *assign \\\\$1 *= $2;" out.v
}

run_yosys -q -p "ghdl --std=08 --emit-layout layout.vhd -e layout; write_verilog -noattr out.v; write_rtlil out.il"

# Records, nested arrays of records.  The first field is in the LSBs, the
# first element of an ascending array is in the MSBs.
check_alias 'r.cnt' 'r\[2:0\]'
check_alias 'r.entries\[1\].valid' 'r\[3\]'
check_alias 'r.entries\[1\].data' 'r\[11:4\]'
check_alias 'r.entries\[0\].valid' 'r\[12\]'
check_alias 'r.entries\[0\].data' 'r\[20:13\]'
# Extended identifier.
check_alias 'r.a:b' 'r\[21\]'
# Descending array, and negative bounds.
check_alias 'n\[3\]' 'n\[15:12\]'
check_alias 'n\[0\]' 'n\[3:0\]'
check_alias 's\[-1\]' 's\[5:4\]'
check_alias 's\[1\]' 's\[1:0\]'
# Multi-dimensional array.
check_alias 'g\[1\]\[5\]' 'g\[7:6\]'
check_alias 'g\[2\]\[4\]' 'g\[1:0\]'
# Ports.
check_alias 'ent_i\[1\].data' 'ent_i\[8:1\]'
check_alias 'ent_o\[0\].valid' 'ent_o\[9\]'
check_alias 'st_i\[entries\]\[0\].data' '\\st_i\[entries\] \[17:10\]'

# Signals are also named with hdlname, so that tools can build a hierarchy.
grep -qF 'attribute \hdlname "r entries[1] data"' out.il
grep -qF 'attribute \hdlname "r a:b"' out.il
grep -qF 'attribute \hdlname "g[1][5]"' out.il
grep -qF 'attribute \hdlname "ent_i[0] valid"' out.il

# A plain vector has no alias.
if grep -q 'plain\[' out.v; then
    echo "unexpected wire for plain"
    exit 1
fi

# Without the layout, nothing is added.
run_yosys -q -p "ghdl --std=08 layout.vhd -e layout; write_verilog -noattr out_nolayout.v; write_rtlil out_nolayout.il"
if grep -q 'entries\[' out_nolayout.v; then
    echo "unexpected layout wires"
    exit 1
fi
if grep -q hdlname out_nolayout.il; then
    echo "unexpected hdlname attribute"
    exit 1
fi

clean
rm -f out*.v out*.il
echo OK
