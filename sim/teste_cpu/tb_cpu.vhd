library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.mem_init_pkg.all;

entity tb_cpu is
end tb_cpu;

architecture sim of tb_cpu is
  signal clk, mem_clk, reset : std_logic := '1';
  signal ce, rw, bw, sack    : std_logic;
  signal i_address, instruction, d_address, data_in, data_out : std_logic_vector(31 downto 0);
  signal ce_ram : std_logic;
  signal done   : boolean := false;
begin
  clk <= not clk after 10 ns when not done;
  mem_clk <= not clk;

  cpu : entity work.MIPS_S
    port map (clock => clk, reset => reset, ce => ce, rw => rw, bw => bw,
              suspend => '0', suspend_ack => sack,
              i_address => i_address, instruction => instruction,
              d_address => d_address, data_in => data_in, data_out => data_out);
  rom : entity work.program_memory
    port map (clock => mem_clk, address => i_address(PROG_ADDR_BITS + 1 downto 2),
              instruction => instruction);
  ce_ram <= ce;
  ram : entity work.data_memory
    port map (clock => mem_clk, ce => ce_ram, we => rw, bw => bw,
              address => d_address(DATA_ADDR_BITS + 1 downto 2),
              byte_choice => d_address(1 downto 0), data_in => data_out, data_out => data_in);

  checker : process
    file f : text open read_mode is "esperado.txt";
    variable l : line;
    variable s : string(1 to 8);
    variable c : character;
    variable sz, n, errs : integer := 0;
    variable exp_a, exp_v, got_v : std_logic_vector(31 downto 0);
  begin
    wait for 45 ns;
    reset <= '0';
    while not endfile(f) loop
      readline(f, l);
      hread(l, exp_a); read(l, c); hread(l, exp_v); read(l, c); read(l, sz);
      wait until rising_edge(mem_clk) and ce = '1' and rw = '0' for 200 us;
      if ce /= '1' then
        report "TIMEOUT esperando escrita " & integer'image(n) severity failure;
      end if;
      got_v := data_out;
      if sz = 1 then got_v := x"000000" & data_out(7 downto 0); end if;
      if d_address /= exp_a or got_v /= exp_v then
        report "ERRO escrita " & integer'image(n) & ": end " & to_hstring(d_address) &
               " = " & to_hstring(got_v) & ", esperado end " & to_hstring(exp_a) &
               " = " & to_hstring(exp_v) severity error;
        errs := errs + 1;
      end if;
      n := n + 1;
    end loop;
    if errs = 0 then
      report "MIPS_S OK: " & integer'image(n) & " escritas iguais ao simulador";
    else
      report integer'image(errs) & " ERROS" severity failure;
    end if;
    done <= true;
    wait;
  end process;
end sim;
