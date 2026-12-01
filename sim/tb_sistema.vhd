library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb_sistema is
  generic (CAPTURE_FRAME : natural := 3;
           PRESS_B_AT    : natural := 0);
end tb_sistema;

architecture sim of tb_sistema is
  signal clk    : std_logic := '0';
  signal button : std_logic_vector(2 downto 0) := "111";
  signal sw     : std_logic_vector(9 downto 0) := (9 => '1', others => '0');
  signal ledg   : std_logic_vector(9 downto 0);
  signal hs, vs : std_logic;
  signal r, g, b : std_logic_vector(3 downto 0);
  signal done   : boolean := false;
begin
  clk <= not clk after 10 ns when not done;

  dut : entity work.de0_gremio_invaders
    port map (CLOCK_50 => clk, BUTTON => button, SW => sw, LEDG => ledg,
              VGA_HS => hs, VGA_VS => vs, VGA_R => r, VGA_G => g, VGA_B => b);

  capture : process
    file f : text;
    variable l : line;
    variable y, x : integer;
    type line_t is array (0 to 639) of std_logic_vector(11 downto 0);
    variable buf : line_t;
  begin
    wait for 500 ns;
    sw(9) <= '0';
    for k in 1 to CAPTURE_FRAME loop
      wait until rising_edge(vs);
      if PRESS_B_AT /= 0 and k = PRESS_B_AT then button(1) <= '0'; end if;
      if PRESS_B_AT /= 0 and k = PRESS_B_AT + 2 then button(1) <= '1'; end if;
      report "quadro VGA " & integer'image(k) & " em " & time'image(now);
    end loop;
    file_open(f, "sistema.ppm", write_mode);
    write(l, string'("P3")); writeline(f, l);
    write(l, string'("640 480")); writeline(f, l);
    write(l, string'("255")); writeline(f, l);
    for k in 0 to 511 loop
      wait until rising_edge(hs);
      y := k - 32;
      for i in 0 to 687 loop
        wait until falling_edge(clk);
        x := i - 48;
        if x >= 0 and y >= 0 then
          buf(x) := r & g & b;
        end if;
        wait until falling_edge(clk);
      end loop;
      if y >= 0 then
        for xx in 0 to 639 loop
          write(l, to_integer(unsigned(buf(xx)(11 downto 8))) * 17); write(l, ' ');
          write(l, to_integer(unsigned(buf(xx)(7 downto 4))) * 17);  write(l, ' ');
          write(l, to_integer(unsigned(buf(xx)(3 downto 0))) * 17);  write(l, ' ');
        end loop;
        writeline(f, l);
      end if;
    end loop;
    file_close(f);
    report "Quadro gravado em sistema.ppm";
    done <= true;
    wait;
  end process;
end sim;
