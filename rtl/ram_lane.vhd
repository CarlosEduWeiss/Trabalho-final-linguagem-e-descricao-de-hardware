library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mem_init_pkg.all;

entity ram_lane is
  generic (LANE : natural := 0);
  port (
    clock : in  std_logic;
    we    : in  std_logic;
    addr  : in  std_logic_vector(DATA_ADDR_BITS-1 downto 0);
    din   : in  std_logic_vector(7 downto 0);
    dout  : out std_logic_vector(7 downto 0)
  );
end ram_lane;

architecture rtl of ram_lane is
  signal ram : data_lane := data_init(LANE);
begin
  process(clock)
  begin
    if rising_edge(clock) then
      if we = '1' then
        ram(to_integer(unsigned(addr))) <= din;
      end if;
      dout <= ram(to_integer(unsigned(addr)));
    end if;
  end process;
end rtl;
