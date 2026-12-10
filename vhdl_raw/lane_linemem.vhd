library ieee;
use ieee.std_logic_1164.all;

entity lane_linemem is
  port (clk      : in  std_logic;
        reset    : in  std_logic;
        write_en : in  std_logic;
        data_in  : in  std_logic_vector(23 downto 0);
        data_out : out std_logic_vector(23 downto 0));
end lane_linemem;

architecture behave of lane_linemem is
  constant LINE_MAX : integer := 63;
  type ram_array is array (0 to LINE_MAX) of std_logic_vector(23 downto 0);
  signal ram : ram_array := (others => (others => '0'));
begin
  process
    variable wr_address : integer range 0 to LINE_MAX := 0;
    variable rd_address : integer range 0 to LINE_MAX := 1;
  begin
    wait until rising_edge(clk);
    if (write_en = '1') then
      data_out        <= ram(rd_address);
      ram(wr_address) <= data_in;
    end if;
    if (reset = '1') then
      wr_address := 0;
      rd_address := 1;
    elsif (write_en = '1') then
      wr_address := rd_address;
      if (rd_address = LINE_MAX) then
        rd_address := 0;
      else
        rd_address := rd_address + 1;
      end if;
    end if;
  end process;
end behave;
