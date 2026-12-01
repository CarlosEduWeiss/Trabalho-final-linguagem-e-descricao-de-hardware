library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mem_init_pkg.all;

entity program_memory is
  port (
    clock       : in  std_logic;
    address     : in  std_logic_vector(PROG_ADDR_BITS-1 downto 0);
    instruction : out std_logic_vector(31 downto 0)
  );
end program_memory;

architecture rtl of program_memory is
  constant rom : word_array(0 to 2**PROG_ADDR_BITS-1) := PROG_INIT;
begin
  process(clock)
  begin
    if rising_edge(clock) then
      instruction <= rom(to_integer(unsigned(address)));
    end if;
  end process;
end rtl;
