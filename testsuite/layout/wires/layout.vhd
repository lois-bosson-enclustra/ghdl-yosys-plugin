library ieee;
use ieee.std_logic_1164.all;

package layout_pkg is
  type entry_t is record
    valid : std_logic;
    data  : std_logic_vector(7 downto 0);
  end record;
  type entries_t is array (0 to 1) of entry_t;
  type state_t is record
    cnt     : std_logic_vector(2 downto 0);
    entries : entries_t;
    \a:b\   : std_logic;
  end record;
  type nibbles_t is array (3 downto 0) of std_logic_vector(0 to 3);
  type grid_t is array (1 to 2, 5 downto 4) of std_logic_vector(1 downto 0);
  type steps_t is array (-1 to 1) of std_logic_vector(1 downto 0);
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.layout_pkg.all;

entity layout is
  port (clk   : in  std_logic;
        d     : in  std_logic_vector(7 downto 0);
        ent_i : in  entries_t;
        st_i  : in  state_t;
        ent_o : out entries_t;
        q     : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of layout is
  signal r, rin : state_t;
  signal n      : nibbles_t;
  signal g      : grid_t;
  signal s      : steps_t;
  signal plain  : std_logic_vector(3 downto 0);
begin
  comb : process (r, d)
    variable v : state_t;
  begin
    v := r;
    v.entries(1).data := d;
    v.\a:b\ := not r.\a:b\;
    rin <= v;
  end process;

  sync : process (clk)
  begin
    if rising_edge(clk) then
      r     <= rin;
      n     <= (others => d(3 downto 0));
      g     <= (others => (others => d(1 downto 0)));
      s     <= (others => d(1 downto 0));
      plain <= d(3 downto 0);
    end if;
  end process;

  q <= r.entries(1).data xor st_i.entries(0).data xor ent_i(1).data
       xor (g(1, 5) & g(2, 4) & g(1, 4) & g(2, 5))
       xor (s(-1) & s(0) & s(1) & "00") xor (plain & plain)
       xor (n(3) & n(0));
  ent_o <= ent_i;
end architecture;
