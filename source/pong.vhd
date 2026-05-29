library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.pong_pkg.all;

entity pong is
    port (
        clk : in std_logic;

        btnC : in std_logic; -- reset
        btnU : in std_logic; -- left paddle up
        btnL : in std_logic; -- left paddle down
        btnR : in std_logic; -- right paddle up
        btnD : in std_logic; -- right paddle down

        seg : out std_logic_vector(0 to 6);
        an  : out std_logic_vector(3 downto 0);
        dp  : out std_logic;

        vgaRed   : out std_logic_vector(3 downto 0);
        vgaGreen : out std_logic_vector(3 downto 0);
        vgaBlue  : out std_logic_vector(3 downto 0);
        Hsync    : out std_logic;
        Vsync    : out std_logic
    );
end entity;

architecture rtl of pong is

    signal rst_s : std_logic;

    -- 60 Hz clock signals
    constant CLK_TICKS_PER_FRAME : natural := 1666666; -- 1666666 clk cycles for each 1 Hz in 60 Hz

    signal frame_clk_div : natural range 0 to CLK_TICKS_PER_FRAME := 0;

    -- pong signals
    signal frame_tick_s : std_logic;
    signal left_paddle_up_s    : std_logic;
    signal left_paddle_down_s  : std_logic;
    signal right_paddle_up_s   : std_logic;
    signal right_paddle_down_s : std_logic;
    signal left_paddle_y_s  : position_t;
    signal right_paddle_y_s : position_t;
    signal ball_x_s : position_t;
    signal ball_y_s : position_t;
    signal score_left_s : unsigned(7 downto 0);
    signal score_right_s : unsigned(7 downto 0);

    -- pong_renderer signals
    signal color_s : color_t;
    signal seg0_s  : std_logic_vector(0 to 6);
    signal seg1_s  : std_logic_vector(0 to 6);
    signal seg2_s  : std_logic_vector(0 to 6);
    signal seg3_s  : std_logic_vector(0 to 6);

    -- vga_controller signals
    signal video_on_s : std_logic; 
    signal pixel_x_s  : unsigned(9 downto 0);
    signal pixel_y_s  : unsigned(9 downto 0);
    signal hsync_s : std_logic;
    signal vsync_s : std_logic;

    -- etc
    signal seg_clk_div : unsigned(17 downto 0);

begin

    seg <=  seg0_s when seg_clk_div(17 downto 16) = "00" else
            seg1_s when seg_clk_div(17 downto 16) = "01" else
            seg2_s when seg_clk_div(17 downto 16) = "10" else
            seg3_s;

    an  <= "1110" when seg_clk_div(17 downto 16) = "00" else
           "1101" when seg_clk_div(17 downto 16) = "01" else
           "1011" when seg_clk_div(17 downto 16) = "10" else
           "0111";

    dp <= '1';

    vgaRed   <= color_s(11 downto 8);
    vgaGreen <= color_s(7  downto 4);
    vgaBlue  <= color_s(3  downto 0);

    Hsync <= hsync_s;
    Vsync <= vsync_s;

    -- 60 Hz clock gen
    process (clk)
    begin
        if rising_edge(clk) then
            if frame_clk_div = CLK_TICKS_PER_FRAME then
                frame_clk_div <= 0;
                frame_tick_s <= '1';
            else
                frame_clk_div <= frame_clk_div + 1;
                frame_tick_s <= '0';
            end if;

            seg_clk_div <= seg_clk_div + 1;

        end if;
    end process;
    
   seg0_inst: entity work.seven_seg_decoder port map(
        hex => std_logic_vector(score_right_s(3 downto 0)),
        seg => seg0_s
   );

   seg1_inst: entity work.seven_seg_decoder port map(
        hex => std_logic_vector(score_right_s(7 downto 4)),
        seg => seg1_s
   );

   seg2_inst: entity work.seven_seg_decoder port map(
        hex => std_logic_vector(score_left_s(3 downto 0)),
        seg => seg2_s
   );

   seg3_inst: entity work.seven_seg_decoder port map(
        hex => std_logic_vector(score_left_s(7 downto 4)),
        seg => seg3_s
   );

--  rst_s <= btnC;
    debounce_btnC: entity work.debounce
        port map(
            clk => clk,
            dirty_signal => btnC,
            clean_signal => rst_s
        );

--  left_paddle_up_s <= btnU;
    debounce_btnU: entity work.debounce
        port map(
            clk => clk,
            dirty_signal => btnU,
            clean_signal => left_paddle_up_s
        );

--  left_paddle_down_s <= btnL;
    debounce_btnL: entity work.debounce
        port map(
            clk => clk,
            dirty_signal => btnL,
            clean_signal => left_paddle_down_s
        );
--  right_paddle_up_s <= btnR;
    debounce_btnR: entity work.debounce
        port map(
            clk => clk,
            dirty_signal => btnR,
            clean_signal => right_paddle_up_s
        );

--  right_paddle_down_s <= btnD;
    debounce_btnD: entity work.debounce
        port map(
            clk => clk,
            dirty_signal => btnD,
            clean_signal => right_paddle_down_s
        );

    -- Pong game instance
    pong_game_inst: entity work.pong_game
        port map(
            clk => clk,
            rst => rst_s,
            frame_tick => frame_tick_s,
            left_paddle_up => left_paddle_up_s,
            left_paddle_down => left_paddle_down_s,
            right_paddle_up => right_paddle_up_s,
            right_paddle_down => right_paddle_down_s,
            left_paddle_y => left_paddle_y_s,
            right_paddle_y => right_paddle_y_s,
            ball_x => ball_x_s,
            ball_y => ball_y_s,
            score_left => score_left_s,
            score_right => score_right_s
        );

    -- Pong renderer instance
    pong_renderer_inst: entity work.pong_renderer
        port map (
            left_paddle_y => left_paddle_y_s,
            right_paddle_y => right_paddle_y_s,
            ball_x => ball_x_s,
            ball_y => ball_y_s,
            pixel_x => pixel_x_s,
            pixel_y => pixel_y_s,
            video_on => video_on_s,
            color => color_s
        );

    -- VGA controller instance
    vga_controller_inst: entity work.vga_controller
        port map (
            clk => clk,
            rst => rst_s,
            pixel_x => pixel_x_s,
            pixel_y => pixel_y_s,
            video_on => video_on_s,
            hsync => hsync_s,
            vsync => vsync_s
        );

end architecture;
