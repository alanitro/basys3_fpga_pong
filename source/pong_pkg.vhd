library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pong_pkg is

    constant SCREEN_WIDTH  : integer := 640;
    constant SCREEN_HEIGHT : integer := 480;

    constant PADDLE_WIDTH   : integer := 8;
    constant PADDLE_HEIGHT  : integer := 80;
    constant PADDLE_SPEED   : integer := 4;
    constant LEFT_PADDLE_X  : integer := PADDLE_WIDTH;
    constant RIGHT_PADDLE_X : integer := SCREEN_WIDTH - PADDLE_WIDTH;

    constant BALL_SIZE     : integer := 8;
    constant BALL_SPEED_X  : integer := 3;
    constant BALL_SPEED_Y  : integer := 2;

    subtype position_t is unsigned(9 downto 0);

    subtype pixel_x_t is unsigned(9 downto 0); -- 0 to 799 fits
    subtype pixel_y_t is unsigned(9 downto 0); -- 0 to 524 fits

    subtype color_t is std_logic_vector(11 downto 0);

    constant COLOR_BACKGROUND : color_t := "000000000000";
    constant COLOR_PADDLE     : color_t := "111101110000";
    constant COLOR_BALL       : color_t := "111101110000";

end package;
