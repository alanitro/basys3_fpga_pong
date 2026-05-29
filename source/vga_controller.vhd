library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_controller is
    port (
        clk : in std_logic;
        rst : in std_logic;

        pixel_x    : out unsigned(9 downto 0);
        pixel_y    : out unsigned(9 downto 0);
        video_on   : out std_logic;

        hsync : out std_logic;
        vsync : out std_logic
    );
end entity;

architecture rtl of vga_controller is

    -- 640x480 @ 60 Hz VGA timing
    constant H_VISIBLE : natural := 640;
    constant H_FRONT   : natural := 16;
    constant H_SYNC    : natural := 96;
    constant H_BACK    : natural := 48;
    constant H_TOTAL   : natural := H_VISIBLE + H_FRONT + H_SYNC + H_BACK; -- 800

    constant V_VISIBLE : natural := 480;
    constant V_FRONT   : natural := 10;
    constant V_SYNC    : natural := 2;
    constant V_BACK    : natural := 33;
    constant V_TOTAL   : natural := V_VISIBLE + V_FRONT + V_SYNC + V_BACK; -- 525

    signal clk_div : unsigned(1 downto 0) := "00";
    signal vga_clk : std_logic := '0';

    signal h_count : unsigned(9 downto 0) := (others => '0');
    signal v_count : unsigned(9 downto 0) := (others => '0');

begin

    -- outputs
    pixel_x <= h_count;

    pixel_y <= v_count;

    video_on <= '1' when
            h_count < H_VISIBLE and v_count < V_VISIBLE
        else '0';

    hsync <= '0' when
            h_count >= H_VISIBLE + H_FRONT and
            h_count < H_VISIBLE + H_FRONT + H_SYNC
        else '1';

    vsync <= '0' when
            v_count >= V_VISIBLE + V_FRONT and
            v_count < V_VISIBLE + V_FRONT + V_SYNC
        else '1';

    -- 25 MHz clock divider
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                clk_div <= "00";
            else
                clk_div <= clk_div + 1;
            end if;
        end if;
    end process;

    -- 25 MHz VGA clock
    vga_clk <= '1' when clk_div = "00" else '0';

    -- VGA counters
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                h_count <= (others => '0');
                v_count <= (others => '0');
            elsif vga_clk = '1' then
                if h_count = H_TOTAL - 1 then
                    h_count <= (others => '0');

                    if v_count = V_TOTAL - 1 then
                        v_count <= (others => '0');
                    else
                        v_count <= v_count + 1;
                    end if;
                else
                    h_count <= h_count + 1;
                end if;
            end if;
        end if;
    end process;

end architecture;
