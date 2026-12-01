library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mem_init_pkg.all;

entity data_memory is
  port (
    clock       : in  std_logic;
    ce          : in  std_logic;
    we          : in  std_logic;
    bw          : in  std_logic;
    address     : in  std_logic_vector(DATA_ADDR_BITS-1 downto 0);
    byte_choice : in  std_logic_vector(1 downto 0);
    data_in     : in  std_logic_vector(31 downto 0);
    data_out    : out std_logic_vector(31 downto 0)
  );
end data_memory;

architecture rtl of data_memory is
  type addr_array  is array (0 to 3) of unsigned(DATA_ADDR_BITS-1 downto 0);
  type byte_lanes  is array (0 to 3) of std_logic_vector(7 downto 0);

  signal lane_addr  : addr_array;
  signal lane_wdata : byte_lanes;
  signal lane_q     : byte_lanes;
  signal lane_we    : std_logic_vector(3 downto 0);
  signal bc_r       : natural range 0 to 3 := 0;
  signal write_op   : std_logic;
begin

  write_op <= ce and not we;

  lanes_comb : process(address, byte_choice, data_in, bw, write_op)
    variable bc, p : natural range 0 to 3;
  begin
    bc := to_integer(unsigned(byte_choice));
    for k in 0 to 3 loop
      if k < bc then
        lane_addr(k) <= unsigned(address) + 1;
      else
        lane_addr(k) <= unsigned(address);
      end if;
      p := (k - bc) mod 4;
      if bw = '1' then
        lane_wdata(k) <= data_in(7 downto 0);
        if k = bc then lane_we(k) <= write_op; else lane_we(k) <= '0'; end if;
      else
        case p is
          when 0      => lane_wdata(k) <= data_in(7 downto 0);
          when 1      => lane_wdata(k) <= data_in(15 downto 8);
          when 2      => lane_wdata(k) <= data_in(23 downto 16);
          when others => lane_wdata(k) <= data_in(31 downto 24);
        end case;
        lane_we(k)    <= write_op;
      end if;
    end loop;
  end process;

  gen_lanes : for k in 0 to 3 generate
    u_lane : entity work.ram_lane
      generic map (LANE => k)
      port map (clock => clock, we => lane_we(k),
                addr => std_logic_vector(lane_addr(k)),
                din => lane_wdata(k), dout => lane_q(k));
  end generate;

  process(clock)
  begin
    if rising_edge(clock) then
      bc_r <= to_integer(unsigned(byte_choice));
    end if;
  end process;

  out_mux : process(lane_q, bc_r)
  begin
    for p in 0 to 3 loop
      data_out(8*p+7 downto 8*p) <= lane_q((bc_r + p) mod 4);
    end loop;
  end process;

end rtl;
