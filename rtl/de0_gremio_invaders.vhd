library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mem_init_pkg.all;

entity de0_gremio_invaders is
  generic (
    CPU_CLK_DIV : natural := 2
  );
  port (
    CLOCK_50 : in  std_logic;
    BUTTON   : in  std_logic_vector(2 downto 0);
    SW       : in  std_logic_vector(9 downto 0);
    LEDG     : out std_logic_vector(9 downto 0);
    VGA_HS   : out std_logic;
    VGA_VS   : out std_logic;
    VGA_R    : out std_logic_vector(3 downto 0);
    VGA_G    : out std_logic_vector(3 downto 0);
    VGA_B    : out std_logic_vector(3 downto 0)
  );
end de0_gremio_invaders;

architecture rtl of de0_gremio_invaders is

  constant RAM_BASE : std_logic_vector(31 downto 0) := x"10010000";

  signal cpu_clk, mem_clk : std_logic;
  signal div_ff           : std_logic := '0';
  signal reset_sync       : std_logic_vector(2 downto 0) := (others => '1');
  signal reset            : std_logic;

  signal i_address, instruction            : std_logic_vector(31 downto 0);
  signal d_address, data_in, data_out      : std_logic_vector(31 downto 0);
  signal ce, rw, bw, suspend_ack           : std_logic;

  signal sel_ram, sel_io, ce_ram           : std_logic;
  signal ram_rdata, io_rdata               : std_logic_vector(31 downto 0);

  signal keys_raw, keys_s1, keys_s2        : std_logic_vector(4 downto 0) := (others => '0');
  signal blink                             : unsigned(23 downto 0) := (others => '0');

begin

  gen_div1 : if CPU_CLK_DIV = 1 generate
    cpu_clk <= CLOCK_50;
  end generate;
  gen_div2 : if CPU_CLK_DIV /= 1 generate
    process(CLOCK_50)
    begin
      if rising_edge(CLOCK_50) then
        div_ff <= not div_ff;
      end if;
    end process;
    cpu_clk <= div_ff;
  end generate;

  mem_clk <= not cpu_clk;

  process(cpu_clk)
  begin
    if rising_edge(cpu_clk) then
      reset_sync <= reset_sync(1 downto 0) & SW(9);
    end if;
  end process;
  reset <= reset_sync(2);

  u_cpu : entity work.MIPS_S
    port map (
      clock => cpu_clk, reset => reset,
      ce => ce, rw => rw, bw => bw,
      suspend => '0', suspend_ack => suspend_ack,
      i_address => i_address, instruction => instruction,
      d_address => d_address, data_in => data_in, data_out => data_out);

  u_rom : entity work.program_memory
    port map (clock => mem_clk,
              address => i_address(PROG_ADDR_BITS + 1 downto 2),
              instruction => instruction);

  sel_ram <= '1' when d_address(31 downto DATA_ADDR_BITS + 2) =
                      RAM_BASE(31 downto DATA_ADDR_BITS + 2) else '0';
  sel_io  <= '1' when d_address(31 downto 16) = x"FFFF" else '0';
  ce_ram  <= ce and sel_ram;

  u_ram : entity work.data_memory
    port map (clock => mem_clk, ce => ce_ram, we => rw, bw => bw,
              address => d_address(DATA_ADDR_BITS + 1 downto 2),
              byte_choice => d_address(1 downto 0),
              data_in => data_out, data_out => ram_rdata);

  data_in <= ram_rdata when sel_ram = '1' else io_rdata;

  keys_raw <= (not BUTTON(1)) & (not BUTTON(0)) & (not BUTTON(2)) & SW(0) & SW(1);

  process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      keys_s1 <= keys_raw;
      keys_s2 <= keys_s1;
    end if;
  end process;

  u_io : entity work.perifericos
    port map (
      clk50 => CLOCK_50, mem_clk => mem_clk, reset => reset,
      sel => sel_io, ce => ce, rw => rw,
      address => d_address(15 downto 0), wdata => data_out, rdata => io_rdata,
      keys => keys_s2,
      vga_hs => VGA_HS, vga_vs => VGA_VS, vga_r => VGA_R, vga_g => VGA_G, vga_b => VGA_B);

  process(cpu_clk)
  begin
    if rising_edge(cpu_clk) then
      blink <= blink + 1;
    end if;
  end process;

  LEDG(4 downto 0) <= keys_s2;
  LEDG(8 downto 5) <= (others => '0');
  LEDG(9)          <= blink(blink'high);

end rtl;
