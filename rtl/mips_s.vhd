library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MIPS_S is
  port (
    clock, reset  : in  std_logic;
    ce, rw, bw    : out std_logic;
    suspend       : in  std_logic;
    suspend_ack   : out std_logic;
    i_address     : out std_logic_vector(31 downto 0);
    instruction   : in  std_logic_vector(31 downto 0);
    d_address     : out std_logic_vector(31 downto 0);
    data_in       : in  std_logic_vector(31 downto 0);
    data_out      : out std_logic_vector(31 downto 0)
  );
end MIPS_S;

architecture rtl of MIPS_S is

  type inst_type is (ADDU, SUBU, AAND, OOR, XXOR, NNOR, SSLL, SLLV, SSRA, SRAV,
                     SSRL, SRLV, ADDIU, ANDI, ORI, XORI, LUI, LBU, LW, SB, SW,
                     SLT, SLTU, SLTI, SLTIU, BEQ, BGEZ, BLEZ, BNE, J, JAL, JALR,
                     JR, MULTU, DIVU, MFHI, MFLO, INVALID);
  type state_type is (Sfetch, Sreg, Salu, Sld, Sst, Ssalta, Swbk);
  type bank_type  is array (0 to 31) of unsigned(31 downto 0);

  signal PS : state_type := Sfetch;
  signal i  : inst_type;

  signal PC   : unsigned(31 downto 0) := x"00400000";
  signal NPC, IR_u, R1, R2, R3, RALU, MDR, HI, LO : unsigned(31 downto 0) := (others => '0');
  signal IR   : std_logic_vector(31 downto 0) := (others => '0');
  signal bank : bank_type := (others => (others => '0'));

  signal rs, rt, rd : natural range 0 to 31;
  signal op1, op2, alu_out : unsigned(31 downto 0);
  signal jump     : std_logic;
  signal is_branch: std_logic;

  signal md_busy  : std_logic := '0';
  signal md_done  : std_logic := '0';
  signal md_count : unsigned(5 downto 0) := (others => '0');
  signal md_acc   : unsigned(63 downto 0) := (others => '0');
  signal md_op    : unsigned(31 downto 0) := (others => '0');

begin

  IR_u <= unsigned(IR);
  rs <= to_integer(unsigned(IR(25 downto 21)));
  rt <= to_integer(unsigned(IR(20 downto 16)));
  rd <= to_integer(unsigned(IR(15 downto 11)));

  i <= ADDU  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100001" else
       SUBU  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100011" else
       AAND  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100100" else
       OOR   when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100101" else
       XXOR  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100110" else
       NNOR  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000100111" else
       SSLL  when IR(31 downto 21) = "00000000000" and IR(5 downto 0) = "000000" else
       SLLV  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000000100" else
       SSRA  when IR(31 downto 21) = "00000000000" and IR(5 downto 0) = "000011" else
       SRAV  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000000111" else
       SSRL  when IR(31 downto 21) = "00000000000" and IR(5 downto 0) = "000010" else
       SRLV  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000000110" else
       SLT   when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000101010" else
       SLTU  when IR(31 downto 26) = "000000" and IR(10 downto 0) = "00000101011" else
       JR    when IR(31 downto 26) = "000000" and IR(20 downto 0) = "000000000000000001000" else
       JALR  when IR(31 downto 26) = "000000" and IR(20 downto 16) = "00000" and IR(10 downto 0) = "00000001001" else
       MULTU when IR(31 downto 26) = "000000" and IR(15 downto 0) = x"0019" else
       DIVU  when IR(31 downto 26) = "000000" and IR(15 downto 0) = x"001B" else
       MFHI  when IR(31 downto 16) = x"0000" and IR(10 downto 0) = "00000010000" else
       MFLO  when IR(31 downto 16) = x"0000" and IR(10 downto 0) = "00000010010" else
       ADDIU when IR(31 downto 26) = "001001" else
       ANDI  when IR(31 downto 26) = "001100" else
       ORI   when IR(31 downto 26) = "001101" else
       XORI  when IR(31 downto 26) = "001110" else
       LUI   when IR(31 downto 21) = "00111100000" else
       SLTI  when IR(31 downto 26) = "001010" else
       SLTIU when IR(31 downto 26) = "001011" else
       LW    when IR(31 downto 26) = "100011" else
       LBU   when IR(31 downto 26) = "100100" else
       SW    when IR(31 downto 26) = "101011" else
       SB    when IR(31 downto 26) = "101000" else
       BEQ   when IR(31 downto 26) = "000100" else
       BNE   when IR(31 downto 26) = "000101" else
       BLEZ  when IR(31 downto 26) = "000110" and IR(20 downto 16) = "00000" else
       BGEZ  when IR(31 downto 26) = "000001" and IR(20 downto 16) = "00001" else
       J     when IR(31 downto 26) = "000010" else
       JAL   when IR(31 downto 26) = "000011" else
       INVALID;

  is_branch <= '1' when i = BEQ or i = BNE or i = BLEZ or i = BGEZ else '0';

  op1 <= NPC when is_branch = '1' else R1;
  op2 <= R2 when i = ADDU or i = SUBU or i = AAND or i = OOR or i = XXOR or
                 i = NNOR or i = SLT or i = SLTU or i = SLLV or i = SRAV or
                 i = SRLV else R3;

  alu : process(i, op1, op2, R1, R2, IR)
    variable sh : natural range 0 to 31;
  begin
    sh := to_integer(unsigned(IR(10 downto 6)));
    case i is
      when SUBU          => alu_out <= op1 - op2;
      when AAND | ANDI   => alu_out <= op1 and op2;
      when OOR  | ORI    => alu_out <= op1 or op2;
      when XXOR | XORI   => alu_out <= op1 xor op2;
      when NNOR          => alu_out <= op1 nor op2;
      when LUI           => alu_out <= op2(15 downto 0) & x"0000";
      when SLTU | SLTIU  => if op1 < op2 then alu_out <= to_unsigned(1, 32);
                            else alu_out <= to_unsigned(0, 32); end if;
      when SLT  | SLTI   => if signed(op1) < signed(op2) then alu_out <= to_unsigned(1, 32);
                            else alu_out <= to_unsigned(0, 32); end if;
      when J | JAL       => alu_out <= NPC(31 downto 28) & unsigned(IR(25 downto 0)) & "00";
      when JR | JALR     => alu_out <= R1;
      when SSLL          => alu_out <= shift_left(R2, sh);
      when SSRL          => alu_out <= shift_right(R2, sh);
      when SSRA          => alu_out <= unsigned(shift_right(signed(R2), sh));
      when SLLV          => alu_out <= shift_left(R2, to_integer(R1(4 downto 0)));
      when SRLV          => alu_out <= shift_right(R2, to_integer(R1(4 downto 0)));
      when SRAV          => alu_out <= unsigned(shift_right(signed(R2), to_integer(R1(4 downto 0))));
      when others        => alu_out <= op1 + op2;
    end case;
  end process;

  jump <= '1' when (i = BEQ  and R1 = R2) or (i = BNE and R1 /= R2) or
                   (i = BGEZ and signed(R1) >= 0) or (i = BLEZ and signed(R1) <= 0)
          else '0';

  process(clock)
    variable q : unsigned(32 downto 0);
  begin
    if rising_edge(clock) then
      if reset = '1' then
        PS <= Sfetch;
        PC <= x"00400000";
        md_busy <= '0'; md_done <= '0';
      else
        case PS is

          when Sfetch =>
            if suspend = '0' then
              IR  <= instruction;
              NPC <= PC + 4;
              PS  <= Sreg;
            end if;

          when Sreg =>
            R1 <= bank(rs);
            R2 <= bank(rt);
            if is_branch = '1' then
              R3 <= unsigned(resize(signed(IR(15 downto 0)), 30)) & "00";
            elsif i = ANDI or i = ORI or i = XORI then
              R3 <= resize(unsigned(IR(15 downto 0)), 32);
            else
              R3 <= unsigned(resize(signed(IR(15 downto 0)), 32));
            end if;
            md_done <= '0';
            PS <= Salu;

          when Salu =>
            RALU <= alu_out;
            if i = MULTU or i = DIVU then
              if md_done = '1' then
                HI <= md_acc(63 downto 32); LO <= md_acc(31 downto 0);
                md_done <= '0';
                PC <= NPC;
                PS <= Sfetch;
              elsif md_busy = '0' then
                md_busy  <= '1';
                md_count <= (others => '0');
                if i = MULTU then
                  md_acc <= x"00000000" & R2;
                  md_op  <= R1;
                else
                  md_acc <= x"00000000" & R1;
                  md_op  <= R2;
                end if;
              else
                if i = MULTU then
                  if md_acc(0) = '1' then
                    q := ('0' & md_acc(63 downto 32)) + ('0' & md_op);
                  else
                    q := '0' & md_acc(63 downto 32);
                  end if;
                  md_acc <= q & md_acc(31 downto 1);
                else
                  q := md_acc(63 downto 31) - ('0' & md_op);
                  if q(32) = '0' then
                    md_acc <= q(31 downto 0) & md_acc(30 downto 0) & '1';
                  else
                    md_acc <= md_acc(62 downto 0) & '0';
                  end if;
                end if;
                md_count <= md_count + 1;
                if md_count = 31 then
                  md_busy <= '0';
                  md_done <= '1';
                end if;
              end if;
            elsif i = LW or i = LBU then
              PS <= Sld;
            elsif i = SW or i = SB then
              PS <= Sst;
            elsif is_branch = '1' or i = J or i = JAL or i = JR or i = JALR then
              PS <= Ssalta;
            else
              PS <= Swbk;
            end if;

          when Sld =>
            if i = LBU then
              MDR <= resize(unsigned(data_in(7 downto 0)), 32);
            else
              MDR <= unsigned(data_in);
            end if;
            PS <= Swbk;

          when Sst =>
            PC <= NPC;
            PS <= Sfetch;

          when Ssalta =>
            if (is_branch = '1' and jump = '1') or i = J or i = JAL or i = JR or i = JALR then
              PC <= RALU;
            else
              PC <= NPC;
            end if;
            if i = JAL then
              bank(31) <= NPC;
            elsif i = JALR and rd /= 0 then
              bank(rd) <= NPC;
            end if;
            PS <= Sfetch;

          when Swbk =>
            if i = ADDU or i = SUBU or i = AAND or i = OOR or i = XXOR or i = NNOR or
               i = SLT or i = SLTU or i = SSLL or i = SLLV or i = SSRA or i = SRAV or
               i = SSRL or i = SRLV then
              if rd /= 0 then bank(rd) <= RALU; end if;
            elsif i = MFHI then
              if rd /= 0 then bank(rd) <= HI; end if;
            elsif i = MFLO then
              if rd /= 0 then bank(rd) <= LO; end if;
            elsif i = LW or i = LBU then
              if rt /= 0 then bank(rt) <= MDR; end if;
            elsif i /= INVALID then
              if rt /= 0 then bank(rt) <= RALU; end if;
            end if;
            PC <= NPC;
            PS <= Sfetch;

        end case;
      end if;
    end if;
  end process;

  i_address   <= std_logic_vector(PC);
  d_address   <= std_logic_vector(RALU);
  data_out    <= std_logic_vector(R2);
  ce          <= '1' when PS = Sld or PS = Sst else '0';
  rw          <= '0' when PS = Sst else '1';
  bw          <= '1' when PS = Sst and i = SB else '0';
  suspend_ack <= '1' when PS = Sfetch and suspend = '1' else '0';

end rtl;
