library ieee;
use ieee.std_logic_1164.all;

package mem_init_pkg is
  constant PROG_ADDR_BITS : natural := 11;
  constant DATA_ADDR_BITS : natural := 11;

  type word_array is array (natural range <>) of std_logic_vector(31 downto 0);
  type byte_array is array (natural range <>) of std_logic_vector(7 downto 0);
  subtype data_lane is byte_array(0 to 2**DATA_ADDR_BITS-1);

  constant PROG_INIT : word_array(0 to 2**PROG_ADDR_BITS-1) := (
    0 => x"3c101001", 1 => x"36100010", 2 => x"3c08dead", 3 => x"3508beef", 4 => x"3c091234",
    5 => x"35295678", 6 => x"240afff9", 7 => x"240b000d", 8 => x"01096021", 9 => x"ae0c0000",
    10 => x"01286023", 11 => x"ae0c0004", 12 => x"01096024", 13 => x"ae0c0008", 14 => x"01096025",
    15 => x"ae0c000c", 16 => x"01096026", 17 => x"ae0c0010", 18 => x"01096027", 19 => x"ae0c0014",
    20 => x"310cf0f0", 21 => x"ae0c0018", 22 => x"354c8000", 23 => x"ae0c001c", 24 => x"390cffff",
    25 => x"ae0c0020", 26 => x"000861c0", 27 => x"ae0c0024", 28 => x"00086242", 29 => x"ae0c0028",
    30 => x"00086243", 31 => x"ae0c002c", 32 => x"01696004", 33 => x"ae0c0030", 34 => x"01686006",
    35 => x"ae0c0034", 36 => x"01686007", 37 => x"ae0c0038", 38 => x"014b602a", 39 => x"ae0c003c",
    40 => x"014b602b", 41 => x"ae0c0040", 42 => x"294cfffd", 43 => x"ae0c0044", 44 => x"2d6cffff",
    45 => x"ae0c0048", 46 => x"01090019", 47 => x"00006010", 48 => x"ae0c004c", 49 => x"00006012",
    50 => x"ae0c0050", 51 => x"014b0019", 52 => x"00006010", 53 => x"ae0c0054", 54 => x"00006012",
    55 => x"ae0c0058", 56 => x"010b001b", 57 => x"00006012", 58 => x"ae0c005c", 59 => x"00006010",
    60 => x"ae0c0060", 61 => x"0109001b", 62 => x"00006012", 63 => x"ae0c0064", 64 => x"00006010",
    65 => x"ae0c0068", 66 => x"3c111001", 67 => x"922c0001", 68 => x"ae0c006c", 69 => x"922c0007",
    70 => x"ae0c0070", 71 => x"8e2c0004", 72 => x"ae0c0074", 73 => x"a2280009", 74 => x"8e2c0008",
    75 => x"ae0c0078", 76 => x"240d0000", 77 => x"116b0001", 78 => x"25ad0064", 79 => x"25ad0001",
    80 => x"156b0001", 81 => x"25ad0002", 82 => x"05410001", 83 => x"25ad0004", 84 => x"04010001",
    85 => x"25ad00c8", 86 => x"19400001", 87 => x"25ad012c", 88 => x"19600001", 89 => x"25ad0008",
    90 => x"ae0d007c", 91 => x"0c100063", 92 => x"ae020080", 93 => x"3c010040", 94 => x"342e0194",
    95 => x"01c0f809", 96 => x"ae020084", 97 => x"08100067", 98 => x"25ad03e8", 99 => x"24020077",
    100 => x"03e00008", 101 => x"27e20000", 102 => x"03e00008", 103 => x"ae0d0088",
    104 => x"08100068", others => x"00000000"
  );

  constant DATA_INIT_0 : data_lane := (
    0 => x"44", 1 => x"bb", others => x"00"
  );
  constant DATA_INIT_1 : data_lane := (
    0 => x"33", 1 => x"aa", others => x"00"
  );
  constant DATA_INIT_2 : data_lane := (
    0 => x"22", 1 => x"99", others => x"00"
  );
  constant DATA_INIT_3 : data_lane := (
    0 => x"11", 1 => x"88", others => x"00"
  );

  function data_init(lane : natural) return data_lane;
end package;

package body mem_init_pkg is
  function data_init(lane : natural) return data_lane is
  begin
    case lane is
      when 0      => return DATA_INIT_0;
      when 1      => return DATA_INIT_1;
      when 2      => return DATA_INIT_2;
      when others => return DATA_INIT_3;
    end case;
  end function;
end package body;
