-- XMonad config for llama and the laptop: LaserWave colours, Ghostty, Rofi, Xmobar.
-- NixOS compiles this (services.xserver.windowManager.xmonad.config), so
-- there is no ~/.xmonad. Edit it in the repo, run `nixos-rebuild switch`,
-- then press Super+q to restart into the new binary.

import XMonad
import XMonad.Hooks.EwmhDesktops (ewmh, ewmhFullscreen)
import XMonad.Hooks.ManageHelpers (doCenterFloat, isDialog)
import XMonad.Hooks.StatusBar (defToggleStrutsKey, statusBarProp, withEasySB)
import XMonad.Hooks.StatusBar.PP
import XMonad.Layout.Grid (Grid (Grid))
import XMonad.Layout.MultiColumns (multiCol)
import XMonad.Layout.NoBorders (smartBorders)
import XMonad.Layout.Renamed (Rename (Replace), renamed)
import XMonad.Layout.Spacing (spacingWithEdge)
import XMonad.Layout.ThreeColumns (ThreeCol (ThreeColMid))
import qualified XMonad.StackSet as W
import XMonad.Util.EZConfig (additionalKeysP)
import XMonad.Util.SpawnOnce (spawnOnce)

------------------------------------------------------------------------
-- LaserWave palette (github.com/Jaredk3nt/laserwave)

bg, bgAlt, fg, gray, pink, blue, mint, purple, yellow :: String
bg     = "#27212e"
bgAlt  = "#3e3549"
fg     = "#ffffff"
gray   = "#91889b"
pink   = "#eb64b9"
blue   = "#40b4c4"
mint   = "#74dfc4"
purple = "#b381c5"
yellow = "#ffe261"

------------------------------------------------------------------------

main :: IO ()
main =
  getDirectories
    >>= launch
      ( ewmhFullscreen
          . ewmh
          . withEasySB (statusBarProp "xmobar" (pure myXmobarPP)) defToggleStrutsKey
          $ myConfig
      )

myConfig =
  def
    { modMask = mod4Mask -- Super / Windows key
    , terminal = "ghostty"
    , borderWidth = 2
    , normalBorderColor = bgAlt
    , focusedBorderColor = pink
    , workspaces = map show [1 .. 9 :: Int]
    , layoutHook = myLayout
    , manageHook = myManageHook <+> manageHook def
    , startupHook = myStartupHook
    }
    `additionalKeysP` myKeys

-- Added on top of the xmonad defaults:
--   Super+j/k focus, Super+Shift+j/k swap, Super+Space next layout,
--   Super+Shift+Space back to the first layout (Tall),
--   Super+h/l resize master, Super+t re-tile a floating window,
--   Super+1..9 workspace, Super+Shift+1..9 move window there,
--   Super+Shift+c close window, Super+Shift+q quit, Super+b toggle the bar.
myKeys :: [(String, X ())]
myKeys =
  [ ("M-<Return>", spawn "ghostty")
  , ("M-S-<Return>", windows W.swapMaster)
  , ("M-p", spawn "rofi -show drun")
  , ("M-S-p", spawn "rofi -show run")
  , ("M-<Tab>", spawn "rofi -show window")
  , ("M-f", spawn "firefox")
  , ("M-S-f", spawn "brave")
  , ("M-o", spawn "thunar")
  , ("M-S-<Escape>", spawn "power-menu")
  , -- NixOS builds the config; restart into whatever xmonad is now in PATH.
    ("M-q", restart "xmonad" True)
  , -- Lock the screen (the laptop's xss-lock runs the locker; it also
    -- locks on suspend and lid close).
    ("M-C-l", spawn "loginctl lock-session")
  , -- Laptop keys. Harmless where the tools or keys are missing.
    ("<XF86AudioRaiseVolume>", spawn "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
  , ("<XF86AudioLowerVolume>", spawn "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
  , ("<XF86AudioMute>", spawn "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
  , ("<XF86AudioMicMute>", spawn "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
  , ("<XF86MonBrightnessUp>", spawn "brightnessctl -q -c backlight set 5%+")
  , ("<XF86MonBrightnessDown>", spawn "brightnessctl -q -c backlight -n 1% set 5%-")
  , -- Monitors: re-detect after plugging or unplugging a screen.
    ("M-S-m", spawn "autorandr --change --force")
  ]

-- Super+Space goes through these in order. Between them they cover the
-- Windows 11 snap layouts: Tall is both "two halves" (two windows) and "one
-- left, two stacked right" (three windows).
myLayout =
  smartBorders (tall ||| wide ||| Full ||| mainSide ||| columns ||| grid ||| centre)
 where
  tall = named "Tall" $ Tall 1 step (1 / 2)
  wide = named "Wide" $ Mirror (Tall 1 step (1 / 2))
  -- Two thirds for the main window, the rest stacked in a narrow column.
  mainSide = named "Main" $ Tall 1 step (2 / 3)
  -- Equal columns, three at most; further windows stack in the last one.
  -- (0 = no limit on that column; a negative size = equal widths.)
  columns = named "Columns" $ multiCol [1, 1, 0] 1 step (-0.5)
  -- 2x2 with four windows.
  grid = named "Grid" Grid
  -- Main window in the middle half, the others in a quarter on each side.
  centre = named "Centre" $ ThreeColMid 1 step (1 / 2)

  named n = renamed [Replace n] . spacingWithEdge 6
  step = 3 / 100

myManageHook :: ManageHook
myManageHook =
  composeAll
    [ isDialog --> doCenterFloat
    , title =? "Picture-in-Picture" --> doFloat
    , className =? "Pavucontrol" --> doCenterFloat
    ]

myStartupHook :: X ()
myStartupHook = do
  spawnOnce ("xsetroot -cursor_name left_ptr -solid '" ++ bg ++ "'")

myXmobarPP :: PP
myXmobarPP =
  def
    { ppSep = xmobarColor bgAlt "" "  │  "
    , ppWsSep = ""
    , ppCurrent = xmobarColor bg pink . pad
    , ppVisible = xmobarColor blue "" . pad
    , ppHidden = xmobarColor fg "" . pad
    , ppHiddenNoWindows = xmobarColor gray "" . pad
    , ppUrgent = xmobarColor bg yellow . pad
    , ppLayout = xmobarColor purple ""
    , ppTitle = xmobarColor mint "" . shorten 70
    }
