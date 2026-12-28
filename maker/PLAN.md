# Maker build plan: all 25 projects

Studio-first build programme for a home studio in Singapore. Every project reuses one parts kit, one hub and one toolchain.
Prices are rough SGD for parts only (late 2026). **Diff** = difficulty, 1 easy to 5 hard.

## 1. Summary

| Phase | Weeks | Projects | Parts budget |
|---|---|---|---|
| 0 Foundation | 1 | Workbench, hub stack, network, backups | ~S$560 |
| 1 Quick wins | 2–4 | H1 climate, L1 WLED, H3 IR aircon, E5 panel test, L5 sign prototype | ~S$225 |
| 2 Studio core | 5–10 | E1 Eurorack case, E2 utilities, S1 MIDI hub, S3 MIDI-to-CV, S2 controller | ~S$680 |
| 3 Show & stream | 11–16 | L2 DMX node, L3 Ableton→lights, H2 power + ON AIR, H4 macropad, R2 percussion robot | ~S$320 |
| 4 Advanced | 17–26 | R1 slider, R3 kinetic props, S4 Daisy FX, E3 Patch.Init, E4 MI clones, L4 LED wall, H5 voice | ~S$1,250 |
| 5 Optional | 27+ | R4 MeArm, R5 ROS 2 robot, S5 Teensy polysynth | ~S$780 |
| | | **Total (Phases 0–4 core)** | **~S$3,035** |

Pace assumed: about 8–10 hours a week (evenings and weekends). Commercial equivalents of the DMX node, MIDI hub, macropad, Eurorack case and slider cost about S$2,000, so the programme roughly pays for itself before monetisation.

```mermaid
gantt
  dateFormat YYYY-MM-DD
  title Build schedule (weeks from 4 Jan 2027)
  section P0
  Workbench + hub          :p0, 2027-01-04, 7d
  section P1
  H1 L1 H3 E5 L5           :p1, after p0, 21d
  section P2
  E1 E2                    :p2a, after p1, 21d
  S1 S3 S2                 :p2b, after p1, 42d
  section P3
  L2 L3 H2 H4 R2           :p3, after p2b, 42d
  section P4
  R1 R3 S4 E3 E4 L4 H5     :p4, after p3, 70d
  section P5
  R4 R5 S5 (optional)      :p5, after p4, 60d
```

## 2. System architecture

```
                         ┌──────────── Mac Studio ────────────┐
                         │ Ableton/Push 3 · TouchDesigner · QLC+│
                         │ OBS (+ obs→MQTT bridge)              │
                         └───┬──────────┬──────────────┬───────┘
                       USB MIDI      Art-Net/sACN    MQTT
                             │          (Ethernet)     │
   ┌───────────┐   DIN  ┌────▼────┐       │       ┌────▼──────────────────────┐
   │ Synths    │◄──────►│ S1 hub  │       │       │ Hub (Pi 5, Docker)         │
   └───────────┘        └────┬────┘       │       │ Home Assistant · Mosquitto │
                        CV/Gate│           │       │ Zigbee2MQTT · ESPHome      │
                  ┌──────────▼───┐   ┌────▼────┐  └──┬──────────┬─────────────┘
                  │ E1 Eurorack  │   │ L2 DMX  │     │ Zigbee    │ Wi-Fi (IoT VLAN)
                  │ (Behringers, │   │ L1 WLED │   plugs (H2)  ESP32s: H1 H3 ON-AIR
                  │ S3, E2–E4)   │   │ R3 servos│              WLED, R1 FluidNC
                  └──────────────┘   └─────────┘
   Remote access: Tailscale (no open ports) · Backups: encrypted rclone → OCI Object Storage (Always Free)
```

### Hub dashboard (UI mockup, Home Assistant)

```
┌ STUDIO ───────────────────────────────────────────────────────────┐
│ [● ON AIR]   Temp 24.1°C   RH 52% ▁▂▂▃▂▁   Dehumidifier: AUTO (off)│
├───────────────────────────────────────────────────────────────────┤
│ Power   [ Studio ON ▶ ]  [ Studio OFF ■ ]   Mixer ● Ifaces ● Mons ●│
│ Scenes  [ Record ] [ Mix ] [ Stream ] [ Night ]                    │
│ Aircon  24°C  Fan: Quiet  [−] [+]                                  │
│ Lights  WLED backdrop ▓▓▓▓░ 70%  Preset: [Audio] [Warm] [Off]      │
│ Power draw today: 3.2 kWh                                         │
└───────────────────────────────────────────────────────────────────┘
```

## 3. Phase 0: Foundation (week 1)

### 3.1 Workbench (one-time, ~S$300)

| Tool | Pick | ~S$ | Why |
|---|---|---|---|
| Soldering iron | Pinecil V2 (open firmware) + 65 W USB-C PD supply | 60 | Quality and cheap |
| Multimeter | UNI-T UT61E+ or similar | 60 | CV calibration needs 4-digit precision |
| Bench supply | 30 V 5 A switching | 60 | Current-limited first power-up of every board |
| Logic analyser | 8-ch 24 MHz + PulseView (sigrok, free) | 15 | Decodes MIDI, DMX, I2C, UART |
| Consumables | 0.8 mm solder, flux, wick, heat-shrink, Dupont/JST crimper | 60 | |
| Fume extraction | Fan + carbon filter; xTool exhaust ducted outside | 40 | Solder flux and laser fumes |
| Optional | Rigol DHO804 oscilloscope (~S$550), Bambu A1 mini 3D printer (~S$330) | — | Scope for audio/CV debugging, printer for R1/R4/R5 brackets |

### 3.2 Standard parts kit (stock ×3–5 each)

| Job | Part |
|---|---|
| Network devices (lights, home, DMX, servos) | ESP32-S3 DevKit, ESP32-C3 Super Mini, WT32-ETH01 (Ethernet) |
| MIDI/USB devices | Raspberry Pi Pico (RP2040), Teensy 4.0 |
| Audio DSP | Electrosmith Daisy Seed |
| Common ICs | MCP4728 DAC, TL074 op-amp, H11L1 opto (MIDI in), MAX3485 (DMX), 74AHCT125 (LED level shift), IRLZ44N MOSFET, PCA9685 servo driver |
| Connectors | 3.5 mm Thonkiconn jacks, 5-pin DIN, XLR-3, 16-pin Eurorack ribbon, JST-XH |

### 3.3 Hub stack (implemented in `maker/hub/`)

| Component | Purpose | URL / port | Login |
|---|---|---|---|
| Home Assistant | Automation, dashboards | `http://hub.local:8123` | Owner account created at first launch (e.g. `allen`); enable MFA under Profile → Security |
| Mosquitto | MQTT broker | `hub.local:1883` | Users `ha`, `z2m`, `devices`; passwords in `.env` |
| Zigbee2MQTT | Zigbee plugs and sensors | `http://hub.local:8080` | Token `Z2M_FRONTEND_TOKEN` in `.env` |
| ESPHome | Build and flash ESP32 firmware | `http://hub.local:6052` | User `admin`, password `ESPHOME_PASSWORD` in `.env` |

**Hardware:** Raspberry Pi 5 8 GB + NVMe SSD HAT + 256 GB SSD + case (~S$200), SLZB-06M network Zigbee coordinator, Ethernet/PoE (~S$60). A network coordinator avoids USB passthrough, which Docker Desktop on Mac/Windows lacks, so the same stack runs anywhere.

**Steps:**

1. Flash Raspberry Pi OS Lite 64-bit to the SSD; set hostname `hub`, SSH key login only (`PasswordAuthentication no`).
2. `curl -fsSL https://get.docker.com | sh && sudo usermod -aG docker $USER` (re-login).
3. `git clone <this repo> && cd Test/maker/hub && ./scripts/init.sh`
4. Edit `.env`: set `ZIGBEE_COORDINATOR=tcp://<SLZB-06M IP>:6638`. Edit `esphome/secrets.yaml`.
5. `docker compose up -d`, then open `http://hub.local:8123` and create the owner account.
6. HA → Settings → Devices → Add **MQTT** (host `localhost`, user `ha`, password from `.env`) and **ESPHome**.
7. Staging on Mac/Windows: Docker Desktop 4.34+ → enable host networking, then steps 3–5 (Windows: run `init.sh` in WSL2).

**Network and security:**

| Control | Setting |
|---|---|
| IoT segmentation | Separate SSID/VLAN `studio-iot`; IoT can reach the hub only, not the Mac or NAS |
| Remote access | Tailscale on hub + phone (free). No router port forwarding |
| Auth | No anonymous MQTT; ESPHome API encryption key + OTA password per device; HA MFA |
| Cloud devices | Flash Tasmota/ESPHome or use Zigbee; no Tuya cloud accounts |
| Updates | Monthly: `docker compose pull && docker compose up -d`; pin the HA tag after first stable run |
| Backups | HA automatic backups nightly → `rclone` with `crypt` remote → OCI Object Storage (Always Free 20 GB). 3-2-1: SSD, Mac, OCI |
| Power | Pi on a small DC UPS (~S$40); dehumidifier's own humidistat set to 65% as a hardware safety limit |

**Cloud deployment (AWS/OCI):**

| Option | Verdict |
|---|---|
| Local hub + Tailscale + OCI backup ✅ | Selected: local devices need LAN discovery and low latency; cloud adds only backup and remote access |
| Home Assistant on OCI Always Free ARM VM | Rejected: cannot see LAN mDNS/Zigbee; adds latency and an internet dependency for lights and power |
| AWS IoT Core | Rejected: paid per message, overkill for one studio |
| Optional extra | Uptime Kuma on an OCI Always Free VM, joined to Tailscale, alerts by Telegram if the hub goes offline |

## 4. Project build cards

Each card: parts list (BOM), build steps, firmware and acceptance test. "Done" means the acceptance test passes.

### Phase 1: Quick wins

#### H1 · Studio climate monitor + dehumidifier control (Diff 1, 1 day, ~S$40)

| BOM | ESP32-C3 Super Mini (5), SHT40 breakout (6), USB-C 5 V supply (8), Zigbee smart plug Type G 13 A with power metering (15), laser-cut vented case |
|---|---|
| Wiring | SHT40 VIN→3V3, GND→GND, SDA→GPIO6, SCL→GPIO7 |
| Firmware | `maker/hub/esphome/studio-climate.yaml` (done) |
| Automation | `maker/hub/homeassistant/packages/studio.yaml`: on >60% RH for 10 min, off <55% for 10 min (done) |
| Steps | 1. ESPHome dashboard → New device → paste YAML → install over USB once, OTA after. 2. Adopt in HA. 3. Pair plug in Z2M, rename to `switch.studio_dehumidifier`. 4. Mount at synth height, away from aircon outlet |
| Test | Breathe on sensor → RH jumps; set threshold temporarily to 40% → plug switches within 10 min |

#### L1 · WLED audio-reactive backdrop (Diff 1, 1 day, ~S$120)

| BOM | ESP32 DevKit (8), WS2815 12 V 60 LED/m 5 m (40), 12 V 10 A supply (25), 74AHCT125 (2), INMP441 I2S mic (4), 5 A inline fuse, aluminium channel + diffuser (30) |
|---|---|
| Wiring | 12 V → strip + fuse; ESP32 GPIO16 → 74AHCT125 (5 V) → 330 Ω → strip DIN; mic SCK GPIO14, WS GPIO15, SD GPIO32; common ground |
| Firmware | WLED official ESP32 **audioreactive** build via install.wled.me (web flasher) |
| Steps | 1. Flash, join `studio-iot`. 2. LED pref: WS281x, 300 LEDs, GPIO16. 3. Usermods → AudioReactive: I2S, pins above. 4. Sync → enable E1.31/Art-Net receive (for L3). 5. HA auto-discovers WLED |
| Test | Kick drum from monitors drives the effect; HA can set preset; QLC+ Art-Net overrides (Phase 3) |
| Power note | WS2815 max ~14 W/m → 72 W for 5 m; inject 12 V at both ends |

#### H3 · IR aircon control + room scenes (Diff 2, 1 day, ~S$15)

| BOM | ESP32-C3 (5), 940 nm IR LED ×2 + 2N2222 + 47 Ω (2), VS1838B 38 kHz receiver (1), laser-cut wall box |
|---|---|
| Firmware | ESPHome `remote_transmitter` + `climate` platform for your brand (daikin, mitsubishi, fujitsu_general, toshiba, heatpumpir for Panasonic and others); receiver used for remote sync |
| Steps | 1. Point LED at the indoor unit. 2. Add the climate entity to HA. 3. Scenes: **Record** (fan quiet or off, lights dim), **Mix** (24 °C quiet), **Night** (off) |
| Test | HA changes setpoint and fan; physical remote changes are reflected in HA |

#### E5 · Eurorack panel test (Diff 1, hours, ~S$20)

| Spec | Height 128.5 mm; width ≈ HP × 5.08 − 0.3 mm (4 HP = 20.0, 8 HP = 40.3, 12 HP = 60.6); mount holes Ø3.2 mm, centres 3.0 mm from top/bottom edge, 7.5 mm from left edge; for ≥ 10 HP add holes at 7.5 + (HP − 3) × 5.08 mm |
|---|---|
| Materials | **Black opaque acrylic 3 mm**: xTool cuts it. **FR4 panels from JLCPCB**: best finish, design in KiCad (Edge.Cuts + silkscreen). **Anodised aluminium blanks**: xTool engraves (removes dye), cannot cut. **Clear/transparent acrylic: no**, blue diode light passes through |
| Steps | Cut a 4 HP blank, check fit in a rail, then make labelled panels for E2 |
| Test | Blank fits 4 HP gap with screws aligned; jack holes Ø6 mm fit Thonkiconn |

#### L5 · Edge-lit acrylic sign prototype (Diff 1, hours, ~S$30)

| BOM | Pre-cut clear **cast** acrylic 3–5 mm (buy cut, see E5), WS2812B strip 60/m (10), ESP32-C3 (5), USB-C 5 V, 3 mm plywood base with slot (xTool) |
|---|---|
| Steps | 1. Engrave the back mirrored; cover the surface with masking tape or a thin matte coating so the diode can mark it, then peel. 2. Test grid of power/speed first. 3. Cut plywood base with an LED channel. 4. WLED on the C3 |
| Test | Even edge glow, no hot spots; WLED colour control |
| Decision rule | If the diode engrave is not clean after the test grid, outsource acrylic cutting/engraving to a local CO₂ shop and keep the base/electronics in-house |

### Phase 2: Studio core

#### E1 · Eurorack case for the Behringer semi-modulars (Diff 2, 1 week, ~S$350)

| Design | 3 rows × 104 HP × 3U, tilted (0° / 15° / 30°), finger-jointed plywood generated with **boxes.py** (free). Internal width ≈ 530 mm; rail hole spacing 122.5 mm |
|---|---|
| Candidates | Model D, Model 15, Crave, Edge, Grind, Spice, Proton (and S3/E2–E4 modules). Before buying, confirm each has a Eurorack power header and note its HP, depth and ±12 V current from the manual |
| Power | Sum +12 V and −12 V draw, choose a PSU with ≥ 1.5× headroom and enough 16-pin bus headers (Tiptop Zeus family, Doepfer A-100 PSU3, or similar). External mains brick only, no mains wiring inside the case |
| BOM | PSU + busboards (150–250), Z-rails or vector rails 6 × 104 HP + M3 sliding nuts (60), 6 mm or doubled 3 mm birch plywood (30), feet, handles |
| Steps | 1. Inventory HP/depth/current table. 2. Generate boxes.py file; depth = deepest module + 15 mm. 3. Cut on xTool (6 mm needs several passes; air assist on). 4. Glue, sand, oil. 5. Fit rails, PSU, busboards. 6. First power-up empty, then one module at a time |
| Test | All rails measure +12/−12/+5 V ±2% under full load; no hum; red stripe = −12 V on every ribbon |

#### E2 · Utility modules (Diff 1–2, 1 day each, ~S$100)

| Module | Source | HP |
|---|---|---|
| Passive mult (2 × 1→3) | Own design (jacks + wire) | 4 |
| Dual attenuverter + offset | Befaco A*B+C (open-source DIY) | 8 |
| 4-ch mixer | Befaco Hexmix or a TL074 inverting mixer | 8–12 |
| Passive attenuators ×3 | Own design (100 kΩ log pots) | 4 |

Steps: order PCBs from JLC (combine with S3), panels per E5, through-hole solder, power-check on bench supply with current limit. Test: unity gain and offset range measured with the multimeter.

#### S1 · USB-MIDI host hub + DIN router (Diff 2, 1 week, ~S$50)

| BOM | Raspberry Pi Pico (6), USB-A female breakout for PIO host (2), powered USB 2.0 hub 4-port (15), DIN in: H11L1 + 220 Ω + 1N4148, DIN out: 33 Ω to 3.3 V on pin 4 and 10 Ω from TX on pin 5 (MIDI 3.3 V spec), 5 V 3 A supply, laser-cut case |
|---|---|
| Firmware | **rppicomidi/midi2usbhub** (open source): routes between multiple USB-MIDI devices and serial DIN; routing set from a USB serial CLI and saved to flash. Follow its README pin map |
| Steps | 1. Breadboard the Pico + host port + one DIN out. 2. Flash UF2. 3. Route Hydrasynth USB → Minilogue DIN. 4. Add hub, more devices. 5. Box it |
| Test | Mac off: keyboard over USB plays a DIN synth; 30 min of clock with no drift or stuck notes; check latency with the logic analyser (< 2 ms) |
| Limit | Class-compliant USB-MIDI devices only; power-hungry devices go on the powered hub |

#### S3 · MIDI-to-CV/gate Eurorack module (Diff 3, 1–2 weeks, ~S$60)

| Outputs | CV1 pitch, CV2 pitch (duo or split), CV3 velocity, CV4 mod wheel (MCP4728 ch A–D); Gate1, Gate2 (0/5 V) |
|---|---|
| BOM | Pico (6), MCP4728 (5), TL074 (1), H11L1 + DIN (MIDI in), 6 × Thonkiconn, 2N3904 gate drivers, 16-pin Eurorack header, 8 HP panel |
| Circuit | MCP4728 internal 2.048 V ref, gain ×2 → 0–4.096 V → TL074 non-inverting gain 2 → 0–8.19 V (8 octaves, 1 V/oct, 2 mV/step ≈ 2.4 cents); op-amp on ±12 V; Pico from +12 V via 5 V regulator |
| Firmware | Arduino-Pico core + Adafruit TinyUSB (USB MIDI) + MIDI Library (DIN) + Adafruit_MCP4728. Last-note priority, per-octave calibration table stored in flash (to write in Phase 2) |
| Steps | 1. Breadboard DAC + op-amp, measure 1 V steps. 2. Write firmware. 3. Calibrate C1…C8 against the multimeter. 4. KiCad PCB → JLC. 5. Panel |
| Test | Model D tracks within ±5 cents across 5 octaves; gate follows note on/off; works from USB (Ableton) and DIN (S1) |

#### S2 · Custom Ableton controller (Diff 2, 1–2 weeks, ~S$120)

| BOM | Teensy 4.0 (40), 8 × 60 mm slide pots (24), 8 × EC11 encoders with push (12), CD74HC4067 mux ×2 (4), SSD1306 OLED (5), 8 arcade buttons (10), 3 mm black acrylic top (engraved) + plywood box |
|---|---|
| Firmware | Arduino + Teensyduino + **Control Surface** library (tttapa): faders → CC with filtering; encoders → relative CC (Ableton "Relative (2's Comp.)") |
| Steps | 1. Lay out the top in xTool Creative Space, cut and engrave. 2. Wire pots via muxes. 3. Firmware. 4. Ableton MIDI Map mode |
| Test | No CC jitter at rest; encoders don't skip at fast turns; mapped to 8 tracks' sends and macros |

### Phase 3: Show & stream

#### L2 · Art-Net → DMX node (Diff 2, 2 days, ~S$40)

| BOM | WT32-ETH01 (Ethernet ESP32, 12), MAX3485 3.3 V transceiver (2) (isolated module preferred), XLR-3/5 female, 120 Ω terminator, 5 V supply, laser-cut case |
|---|---|
| Firmware | Custom ~80 lines: Art-Net receive (ArtnetEther) → `esp_dmx` output, universe set in a config constant (to write in Phase 3) |
| Steps | 1. Wire MAX3485 DI ← TX, DE/RE ← enable GPIO. 2. Flash. 3. QLC+ → Inputs/Outputs → Art-Net to node IP |
| Test | QLC+ fader moves a fixture; 30 min with no flicker; logic analyser shows 44 Hz DMX frames |
| Why Ethernet | Wi-Fi Art-Net jitters; wired is reliable for live sets |

#### L3 · Ableton → lights sync (Diff 2, 1 day, S$0)

| Path | Ableton "LIGHTS" MIDI track → macOS IAC Driver → **QLC+** (virtual console mapped to notes/CC) → Art-Net → L2 (DMX) and L1 (WLED) |
|---|---|
| Projection | TouchDesigner stays on projection mapping and can send the same Art-Net (DMX Out CHOP) for effects tied to visuals |
| Steps | 1. Enable IAC bus. 2. QLC+ input profile on IAC. 3. Build scenes and chasers, map to notes. 4. Clip per song section |
| Test | Scene changes land on the downbeat at 128 BPM; same set file reproduces the show |

#### H2 · Studio power sequence + ON AIR sign (Diff 2, 2 days, ~S$120)

| BOM | 3 × Zigbee smart plugs Type G 13 A (45) for mixer, interfaces, monitors; ON AIR sign: laser-cut box, black acrylic face with engraved text, WS2812 ring/strip, ESP32-C3 + ESPHome light (25) |
|---|---|
| Logic | `script.studio_power_on/off` in `studio.yaml` (done). OBS → MQTT: small Python bridge on the Mac (obsws-python + paho-mqtt, to write in Phase 3) publishes `studio/obs/streaming`, HA turns the sign red |
| Steps | 1. Pair plugs, rename entities to match the script. 2. Build sign. 3. Bridge as a launchd service. 4. Dashboard buttons |
| Safety | Plug-in devices only. Any fixed-wiring change in Singapore requires a licensed electrician |
| Test | ON: monitors come on last, no thump; OBS "Start streaming" lights the sign within 2 s |

#### H4 · Stream macropad (Diff 2, 3 days, ~S$60)

| BOM | Pico (6), 12 × MX-style switches + keycaps (25), EC11 encoder, 1.5 mm black acrylic switch plate (MX clips need 1.5 mm; 14.0 mm square holes, 19.05 mm pitch), plywood case |
|---|---|
| Firmware | **KMK** (CircuitPython): keys send F13–F24 and Ctrl+Alt combos; encoder = volume |
| Bind | OBS hotkeys (scenes, mute, start/stop), Ableton key map (record, loop, tap tempo) |
| Test | Every key triggers its action with OBS/Ableton in the background |

#### R2 · MIDI percussion robot (Diff 2, 1–2 weeks, ~S$100)

| BOM | 8 × 12 V push solenoids (40), 8 × IRLZ44N + 220 Ω gate + 10 kΩ pull-down + 1N5819 flyback (8), Pico (6), 12 V 5 A supply + 5 A fuse (25), laser-cut clamps/mounts, beaters (felt, wood, metal) |
|---|---|
| Firmware | USB MIDI notes 36–43 → solenoids; pulse 8–30 ms scaled by velocity; hard cap 40 ms on, 30 ms minimum off (heat protection) (to write in Phase 3) |
| Steps | 1. One channel on breadboard, tune pulse for sound. 2. Build 8-channel board. 3. Mount on objects (glass, wood block, pan, bell). 4. Ableton drum rack → MIDI out |
| Test | 16ths at 140 BPM for 5 min; solenoids < 60 °C; no stuck-on channel when USB unplugged |

### Phase 4: Advanced

#### R1 · Motorised camera slider + pan/tilt (Diff 3, 2 weeks, ~S$250)

| BOM | ESP32 + 3 × TMC2209 (FluidNC-compatible board, 40), 3 × NEMA17 (45), 1 m 2020 V-slot + gantry plate + wheels (50), GT2 belt + 20T pulleys + idlers (15), 1:4 GT2 reduction for pan and tilt, limit switch, 12 V 5 A supply, 1/4"-20 camera screw |
|---|---|
| Firmware | **FluidNC** (open source): X = slide, A = pan, B = tilt; web UI; moves are G-code macros (keyframes); TMC2209 stealthChop for silent moves |
| Steps | 1. Build rail and gantry. 2. Configure FluidNC YAML (steps/mm, homing on X). 3. Write macros: "push-in 10 s", "orbit". 4. Trigger from macropad or HA over HTTP |
| Test | Repeat A→B 10 times within 0.5 mm; inaudible on a recording mic at 1 m; payload ≤ 1.5 kg |

#### R3 · Kinetic projection-mapping props (Diff 3, 2 weeks, ~S$120)

| BOM | ESP32-S3 (10), PCA9685 (5), 4–8 × MG996R or MG90S servos (40), separate 6 V 10 A servo supply (25), laser-cut plywood or white acrylic panels |
|---|---|
| Firmware | Custom: Art-Net universe → PCA9685 (one DMX channel = one servo angle, with slew limit) (to write in Phase 4) |
| Steps | 1. Panels on hinges. 2. Servo per panel. 3. TouchDesigner drives DMX channels in sync with the projection timeline |
| Test | Panels move in sync with projected content; no brownout resets (common ground, separate servo supply) |

#### S4 · Daisy Seed FX box (Diff 3, 2 weeks, ~S$90)

| BOM | Daisy Seed (40), 4 × 6.35 mm TRS jacks (stereo in/out), 4 pots, 2 footswitches, 9 V DC centre-negative (check your Seed revision's VIN range), Hammond 1590BB or laser-cut enclosure |
|---|---|
| Firmware | Start with **plugdata** → Daisy export (patch visually) or DaisyExamples (C++). First effects: shimmer reverb, granular delay, looper |
| Note | Seed I/O is line level, fine for synths; add an op-amp buffer before using it for guitar |
| Test | Noise floor inaudible at unity gain; stereo intact; no clicks when switching |

#### E3 · Daisy Patch.Init module (Diff 3, 1–2 weeks, ~S$200)

Buy the assembled module (fits E1), program via libDaisy C++ or plugdata. First patches: dual-mode oscillator, clock divider. Test: CV in/out tracks 1 V/oct after calibration.

#### E4 · Mutable Instruments open-source clones (Diff 4, 1–2 weeks each, ~S$300 for 2)

| Order | Plaits-style macro oscillator → Rings-style resonator → Beads/Clouds-style granular |
|---|---|
| Source | Kits with SMD parts pre-populated (0402/QFN is hard by hand); panels per E5 |
| Licence | Hardware CC-BY-SA, firmware MIT/GPL: clones are legal, but don't sell them under the original module names |
| Test | Firmware boots, all controls respond, 1 V/oct calibrated |

#### L4 · HUB75 LED matrix wall (Diff 3, 1 week, ~S$200)

| BOM | Raspberry Pi 4 (library support for Pi 5 is limited, check before buying) (70), Adafruit RGB Matrix Bonnet (25), 4 × P3 64×32 panels (100), 5 V 20 A supply (30), laser-cut frame |
|---|---|
| Software | hzeller **rpi-rgb-led-matrix**: `led-image-viewer`, `video-viewer`; logos and visualisers |
| Test | 128×64 at 120 Hz+ with no flicker on camera (use `--led-pwm-lsb-nanoseconds` tuning) |

#### H5 · Local voice control (Diff 2, 1 day, ~S$90)

| BOM | Home Assistant Voice Preview Edition |
|---|---|
| Software | Wyoming containers: **speech-to-phrase** (fast on Pi, fixed commands) + Piper TTS; optional faster-whisper on the Mac Studio for free-form speech |
| Commands | "Studio on", "Record mode", "Lights warm", "What's the humidity" |
| Test | Commands work offline (internet unplugged), response < 1 s |

### Phase 5: Optional

| ID | Project | Plan | ~S$ |
|---|---|---|---|
| R4 | MeArm 4-DOF arm | Open-source laser-cut design in 3 mm black acrylic or plywood, 4 × MG90S, ESP32 + PCA9685, joystick or OSC | 60 |
| R5 | ROS 2 mobile robot | **linorobot2** stack: Pi 5 + Ubuntu 24.04 + ROS 2 Jazzy, micro-ROS motor controller, LD19 lidar, IMU, laser-cut chassis; teleop → SLAM → Nav2. LiPo charged in a fireproof bag | 600 |
| S5 | Teensy polysynth | Teensy 4.1 + Audio Adaptor (SGTL5000), Audio System Design Tool, 8 voices, USB host keyboard | 120 |

## 5. PCB strategy

| Board | Method |
|---|---|
| Breakouts, one-offs (S1 DIN, H3) | Perfboard |
| Same-day test boards | xTool paint-mask + etch |
| S3, E2, R2 driver, L2 | KiCad → JLCPCB, combine into one order with economy shipping |
| Front panels (E2–E4, S3) | JLC FR4 panels or xTool black acrylic |

## 6. Risk register

| Risk | Impact | Mitigation |
|---|---|---|
| Mains voltage | Shock, fire | No DIY mains; plug-in smart plugs and external bricks only |
| Eurorack ribbon reversed | Dead modules | Keyed headers; red stripe = −12 V; first power-up on current-limited bench supply |
| Solenoid / servo overheating | Burnt coils, brownouts | Firmware duty-cycle cap; separate supplies, common ground; fuses |
| LiPo (R5) | Fire | Balance charger, fireproof bag, BMS |
| Laser fumes | Health | Never cut PVC/vinyl/FR4; exhaust outside; acrylic and plywood only |
| IoT compromise | Network breach | IoT VLAN, no port forwards, Tailscale, encrypted ESPHome API, MFA |
| Scope creep | Unfinished projects | One active build per phase lane; "Done" = acceptance test passed |
| Humidity on stock | Corroded parts | Parts drawers in a dry box with silica gel (H1 monitors it) |

## 7. Monetisation tie-ins

| Product / channel | From project | Unit cost → price (S$) |
|---|---|---|
| Eurorack blank and custom panels | E5 | 2 → 10–25 |
| Edge-lit signs (names, logos, gifts) | L5 | 12 → 40–80 |
| Laser-cut Eurorack case kits | E1 | 60 → 180–250 |
| Kits / open hardware with donations | S1, S3, L2, H4 | 25 → 60–120 on Tindie |
| Build streams + PCB sponsorship | R2, L3, R1 | Sponsor credits, channel growth |
| Workshops (WLED, Home Assistant, Eurorack DIY) | L1, H1, E2 | 40–80 per seat at makerspaces |

## 8. Status tracker

| ID | Project | Phase | Status |
|---|---|---|---|
| P0 | Hub stack | 0 | Config written; deploy on Pi |
| H1 | Climate monitor | 1 | Firmware + automation written |
| L1 | WLED backdrop | 1 | Not started |
| H3 | IR aircon | 1 | Not started |
| E5 | Panel test | 1 | Not started |
| L5 | Edge-lit sign | 1 | Not started |
| E1 | Eurorack case | 2 | Not started |
| E2 | Utility modules | 2 | Not started |
| S1 | MIDI hub | 2 | Not started |
| S3 | MIDI-to-CV | 2 | Not started |
| S2 | Ableton controller | 2 | Not started |
| L2 | DMX node | 3 | Not started |
| L3 | Ableton → lights | 3 | Not started |
| H2 | Power + ON AIR | 3 | Power script written |
| H4 | Macropad | 3 | Not started |
| R2 | Percussion robot | 3 | Not started |
| R1 | Camera slider | 4 | Not started |
| R3 | Kinetic props | 4 | Not started |
| S4 | Daisy FX | 4 | Not started |
| E3 | Patch.Init | 4 | Not started |
| E4 | MI clones | 4 | Not started |
| L4 | LED wall | 4 | Not started |
| H5 | Local voice | 4 | Not started |
| R4 | MeArm | 5 | Optional |
| R5 | ROS 2 robot | 5 | Optional |
| S5 | Teensy polysynth | 5 | Optional |
