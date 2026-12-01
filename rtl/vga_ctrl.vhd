library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_ctrl is
  port (
    clk    : in  std_logic;
    reset  : in  std_logic;
    pix_en : out std_logic;
    hsync  : out std_logic;
    vsync  : out std_logic;
    active : out std_logic;
    px     : out unsigned(9 downto 0);
    py     : out unsigned(9 downto 0)
  );
end vga_ctrl;

architecture rtl of vga_ctrl is
  constant H_VISIBLE : natural := 640;
  constant H_FRONT   : natural := 16;
  constant H_SYNC    : natural := 96;
  constant H_BACK    : natural := 48;
  constant H_TOTAL   : natural := H_VISIBLE + H_FRONT + H_SYNC + H_BACK;

  constant V_VISIBLE : natural := 480;
  constant V_FRONT   : natural := 10;
  constant V_SYNC    : natural := 2;
  constant V_BACK    : natural := 33;
  constant V_TOTAL   : natural := V_VISIBLE + V_FRONT + V_SYNC + V_BACK;

  signal tick  : std_logic := '0';
  signal hcount : unsigned(9 downto 0) := (others => '0');
  signal vcount : unsigned(9 downto 0) := (others => '0');
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        tick <= '0';
      else
        tick <= not tick;
      end if;
    end if;
  end process;

  process(clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        hcount <= (others => '0');
        vcount <= (others => '0');
      elsif tick = '1' then
        if hcount = H_TOTAL - 1 then
          hcount <= (others => '0');
          if vcount = V_TOTAL - 1 then
            vcount <= (others => '0');
          else
            vcount <= vcount + 1;
          end if;
        else
          hcount <= hcount + 1;
        end if;
      end if;
    end if;
  end process;

  hsync <= '0' when (hcount >= H_VISIBLE + H_FRONT) and
                    (hcount <  H_VISIBLE + H_FRONT + H_SYNC) else '1';
  vsync <= '0' when (vcount >= V_VISIBLE + V_FRONT) and
                    (vcount <  V_VISIBLE + V_FRONT + V_SYNC) else '1';
  active <= '1' when (hcount < H_VISIBLE) and (vcount < V_VISIBLE) else '0';

  pix_en <= tick;
  px     <= hcount;
  py     <= vcount;

end rtl;
