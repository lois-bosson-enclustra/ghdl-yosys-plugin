library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity trace is
  port (clk : in std_logic;
        d   : in std_logic_vector(7 downto 0));
end entity;

architecture rtl of trace is
  type entry_t is record
    valid : std_logic;
    data  : std_logic_vector(7 downto 0);
  end record;
  type entries_t is array (0 to 1) of entry_t;
  type state_t is record
    cnt     : unsigned(2 downto 0);
    entries : entries_t;
  end record;
  signal r : state_t := (cnt => "000", entries => (others => ('0', x"00")));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      r.cnt             <= r.cnt + 1;
      r.entries(1).data <= d;
      r.entries(0)      <= ('1', r.entries(1).data);
    end if;
  end process;

  default clock is rising_edge(clk);
  -- Fails when d is x"ab" two cycles earlier.
  assert always r.entries(0).data /= x"ab";
end architecture;
