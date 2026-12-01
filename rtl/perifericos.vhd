library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity perifericos is
  port (
    clk50    : in  std_logic;
    mem_clk  : in  std_logic;
    reset    : in  std_logic;
    sel      : in  std_logic;
    ce       : in  std_logic;
    rw       : in  std_logic;
    address  : in  std_logic_vector(15 downto 0);
    wdata    : in  std_logic_vector(31 downto 0);
    rdata    : out std_logic_vector(31 downto 0);
    keys     : in  std_logic_vector(4 downto 0);
    vga_hs   : out std_logic;
    vga_vs   : out std_logic;
    vga_r    : out std_logic_vector(3 downto 0);
    vga_g    : out std_logic_vector(3 downto 0);
    vga_b    : out std_logic_vector(3 downto 0)
  );
end perifericos;

architecture rtl of perifericos is
  signal wr, rd       : std_logic;
  signal in_fb        : std_logic;
  signal fb_index     : unsigned(15 downto 0);
  signal ctrl_we      : std_logic;
  signal px_we        : std_logic;
  signal busy         : std_logic;
  signal ftog         : std_logic;
  signal ftog_s       : std_logic_vector(2 downto 0) := (others => '0');
  signal frame_count  : unsigned(31 downto 0) := (others => '0');
  signal lfsr         : std_logic_vector(31 downto 0) := x"ACE1ACE1";
begin

  wr <= sel and ce and not rw;
  rd <= sel and ce and rw;

  fb_index <= unsigned(address) - 8;
  in_fb    <= '1' when unsigned(address) >= 8 and unsigned(address) < 8 + 4096 else '0';
  ctrl_we  <= '1' when wr = '1' and address = x"0000" else '0';
  px_we    <= wr and in_fb;

  u_disp : entity work.led_display
    port map (
      clk => clk50, mem_clk => mem_clk, reset => reset,
      px_we => px_we,
      px_addr => std_logic_vector(fb_index(11 downto 0)),
      px_data => wdata(3 downto 0),
      ctrl_we => ctrl_we, ctrl_clear => wdata(0), busy => busy,
      vga_hs => vga_hs, vga_vs => vga_vs, vga_r => vga_r, vga_g => vga_g, vga_b => vga_b,
      frame_toggle => ftog);

  process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      ftog_s <= ftog_s(1 downto 0) & ftog;
      if reset = '1' then
        frame_count <= (others => '0');
      elsif ftog_s(2) /= ftog_s(1) then
        frame_count <= frame_count + 1;
      end if;
      if lfsr(0) = '1' then
        lfsr <= ('0' & lfsr(31 downto 1)) xor x"80200003";
      else
        lfsr <= '0' & lfsr(31 downto 1);
      end if;
    end if;
  end process;

  process(mem_clk)
  begin
    if rising_edge(mem_clk) then
      if rd = '1' then
        case address is
          when x"0000" => rdata <= (0 => busy, others => '0');
          when x"0004" => rdata <= (31 downto 5 => '0') & keys;
          when x"1010" => rdata <= std_logic_vector(frame_count);
          when x"1014" => rdata <= lfsr;
          when others  => rdata <= (others => '0');
        end case;
      end if;
    end if;
  end process;

end rtl;
