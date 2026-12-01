library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_display is
  port (
    clk       : in  std_logic;
    mem_clk   : in  std_logic;
    reset     : in  std_logic;
    px_we     : in  std_logic;
    px_addr   : in  std_logic_vector(11 downto 0);
    px_data   : in  std_logic_vector(3 downto 0);
    ctrl_we   : in  std_logic;
    ctrl_clear: in  std_logic;
    busy      : out std_logic;
    vga_hs    : out std_logic;
    vga_vs    : out std_logic;
    vga_r     : out std_logic_vector(3 downto 0);
    vga_g     : out std_logic_vector(3 downto 0);
    vga_b     : out std_logic_vector(3 downto 0);
    frame_toggle : out std_logic
  );
end led_display;

architecture rtl of led_display is

  type ram_t is array (0 to 4095) of std_logic_vector(3 downto 0);
  signal back_ram  : ram_t := (others => (others => '0'));
  signal front_ram : ram_t := (others => (others => '0'));

  signal copying   : std_logic := '0';
  signal do_clear  : std_logic := '0';
  signal rd_addr   : unsigned(12 downto 0) := (others => '0');
  signal wr_addr   : unsigned(11 downto 0) := (others => '0');
  signal wr_valid  : std_logic := '0';
  signal back_q    : std_logic_vector(3 downto 0);

  signal back_we   : std_logic;
  signal back_wa   : std_logic_vector(11 downto 0);
  signal back_wd   : std_logic_vector(3 downto 0);

  constant X0 : natural := 96;
  constant Y0 : natural := 16;
  signal pix_en      : std_logic;
  signal hs, vs, act : std_logic;
  signal px, py      : unsigned(9 downto 0);
  signal inside      : std_logic;
  signal border      : std_logic;
  signal front_addr  : std_logic_vector(11 downto 0);
  signal front_q     : std_logic_vector(3 downto 0);
  signal ftog        : std_logic := '0';
  signal vs_prev     : std_logic := '1';

  function div7(n : unsigned(9 downto 0)) return unsigned is
    variable p : unsigned(19 downto 0);
  begin
    p := n * to_unsigned(293, 10);
    return p(16 downto 11);
  end function;

  function palette(c : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    case c is
      when x"0"   => return x"000";
      when x"1"   => return x"E11";
      when x"2"   => return x"F80";
      when x"3"   => return x"EE0";
      when x"4"   => return x"0D0";
      when x"5"   => return x"4AF";
      when x"6"   => return x"E0E";
      when x"7"   => return x"FFF";
      when x"8"   => return x"333";
      when others => return x"F0F";
    end case;
  end function;

begin

  back_we <= (wr_valid and do_clear) when copying = '1' else px_we;
  back_wa <= std_logic_vector(wr_addr) when copying = '1' else px_addr;
  back_wd <= (others => '0')          when copying = '1' else px_data;

  back_port : process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      if back_we = '1' then
        back_ram(to_integer(unsigned(back_wa))) <= back_wd;
      end if;
      back_q <= back_ram(to_integer(rd_addr(11 downto 0)));
    end if;
  end process;

  copier : process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      if reset = '1' then
        copying <= '0'; wr_valid <= '0'; rd_addr <= (others => '0');
      elsif copying = '0' then
        wr_valid <= '0';
        if ctrl_we = '1' then
          copying  <= '1';
          do_clear <= ctrl_clear;
          rd_addr  <= (others => '0');
        end if;
      else
        wr_addr  <= rd_addr(11 downto 0);
        wr_valid <= not rd_addr(12);
        if rd_addr(12) = '1' then
          copying <= '0';
        else
          rd_addr <= rd_addr + 1;
        end if;
      end if;
    end if;
  end process;

  front_write : process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      if copying = '1' and wr_valid = '1' then
        front_ram(to_integer(wr_addr)) <= back_q;
      end if;
    end if;
  end process;

  busy <= copying or ctrl_we;

  u_sync : entity work.vga_ctrl
    port map (clk => clk, reset => reset, pix_en => pix_en,
              hsync => hs, vsync => vs, active => act, px => px, py => py);

  inside <= '1' when px >= X0 and px < X0 + 448 and py >= Y0 and py < Y0 + 448 else '0';
  border <= '1' when act = '1' and inside = '0' and
                     px >= X0 - 4 and px < X0 + 452 and py >= Y0 - 4 and py < Y0 + 452 else '0';

  front_addr <= std_logic_vector(div7(py - Y0)) & std_logic_vector(div7(px - X0));

  front_read : process(clk)
  begin
    if rising_edge(clk) then
      front_q <= front_ram(to_integer(unsigned(front_addr)));
    end if;
  end process;

  output_stage : process(clk)
    variable c : std_logic_vector(11 downto 0);
  begin
    if rising_edge(clk) then
      if reset = '1' then
        vga_hs <= '1'; vga_vs <= '1';
        vga_r <= (others => '0'); vga_g <= (others => '0'); vga_b <= (others => '0');
      elsif pix_en = '1' then
        vga_hs <= hs;
        vga_vs <= vs;
        if act = '1' and inside = '1' then
          c := palette(front_q);
        elsif border = '1' then
          c := x"555";
        else
          c := x"000";
        end if;
        vga_r <= c(11 downto 8); vga_g <= c(7 downto 4); vga_b <= c(3 downto 0);
      end if;
    end if;
  end process;

  process(clk)
  begin
    if rising_edge(clk) then
      vs_prev <= vs;
      if vs_prev = '1' and vs = '0' then
        ftog <= not ftog;
      end if;
    end if;
  end process;
  frame_toggle <= ftog;

end rtl;
