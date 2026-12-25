import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';

const ROOT = path.resolve(process.cwd());
const AUDIO_RHYMES_DIR = path.join(ROOT, 'assets', 'audio', 'rhymes');
const AUDIO_INST_DIR = path.join(ROOT, 'assets', 'audio', 'instruments');
const AUDIO_ANIMALS_DIR = path.join(ROOT, 'assets', 'audio', 'animals');
const AUDIO_BIRDS_DIR = path.join(ROOT, 'assets', 'audio', 'birds');
const IMAGES_DIR = path.join(ROOT, 'assets', 'images', 'covers');
const DATA_DIR = path.join(ROOT, 'assets', 'data');

for (const d of [AUDIO_RHYMES_DIR, AUDIO_INST_DIR, AUDIO_ANIMALS_DIR, AUDIO_BIRDS_DIR, IMAGES_DIR, DATA_DIR]) {
  fs.mkdirSync(d, { recursive: true });
}

// 16kHz mono PCM keeps 20 rhymes + 25 SFX crisp, warm & compact for low-end devices.
const SR = 16000;
const TAU = Math.PI * 2;

const NOTE_FREQ = {
  REST: 0,
  C3: 130.81, D3: 146.83, E3: 164.81, F3: 174.61, G3: 196.00, A3: 220.00, B3: 246.94,
  C4: 261.63, Cs4: 277.18, D4: 293.66, Ds4: 311.13, E4: 329.63, F4: 349.23, Fs4: 369.99, G4: 392.00, Gs4: 415.30, A4: 440.00, Bb4: 466.16, B4: 493.88,
  C5: 523.25, Cs5: 554.37, D5: 587.33, Ds5: 622.25, E5: 659.25, F5: 698.46, Fs5: 739.99, G5: 783.99, A5: 880.00, Bb5: 932.33, B5: 987.77,
  C6: 1046.50,
};

function clamp(v, lo = -1, hi = 1) { return Math.max(lo, Math.min(hi, v)); }

function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function writeWavMono16(filePath, samples, maxPeak = 0.72) {
  let peak = 0;
  for (let i = 0; i < samples.length; i++) {
    const a = Math.abs(samples[i]);
    if (a > peak) peak = a;
  }
  const gain = peak > maxPeak ? maxPeak / peak : (peak > 0.01 && peak < 0.45 ? 0.56 / peak : 1.0);
  const numSamples = samples.length;
  const buf = Buffer.alloc(44 + numSamples * 2);
  buf.write('RIFF', 0);
  buf.writeUInt32LE(36 + numSamples * 2, 4);
  buf.write('WAVE', 8);
  buf.write('fmt ', 12);
  buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20);
  buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(SR, 24);
  buf.writeUInt32LE(SR * 2, 28);
  buf.writeUInt16LE(2, 32);
  buf.writeUInt16LE(16, 34);
  buf.write('data', 36);
  buf.writeUInt32LE(numSamples * 2, 40);
  for (let i = 0; i < numSamples; i++) {
    const s = clamp(samples[i] * gain, -0.95, 0.95);
    buf.writeInt16LE(Math.round(s * 32767), 44 + i * 2);
  }
  fs.writeFileSync(filePath, buf);
  return Math.round((numSamples / SR) * 1000);
}

function addEnvelope(samples, fadeInSec = 0.02, fadeOutSec = 0.08) {
  const fi = Math.floor(fadeInSec * SR);
  const fo = Math.floor(fadeOutSec * SR);
  for (let i = 0; i < fi && i < samples.length; i++) samples[i] *= i / fi;
  for (let i = 0; i < fo && i < samples.length; i++) samples[samples.length - 1 - i] *= i / fo;
  return samples;
}

// ---------- INSTRUMENT SYNTHESIZERS (7 + helpers) ----------

function makeInstrumentSamples() {
  const durations = {};
  const save = (name, samples) => {
    durations[name] = writeWavMono16(path.join(AUDIO_INST_DIR, `${name}.wav`), addEnvelope(samples, 0.004, 0.04));
  };

  // Piano (warm C-major chord arpeggio feel)
  {
    const len = Math.floor(SR * 0.72);
    const out = new Float32Array(len);
    const chord = [261.63, 329.63, 392.00];
    chord.forEach((f, idx) => {
      const st = Math.floor(idx * 0.015 * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        const env = Math.min(1, t / 0.006) * Math.exp(-t * 4.0);
        out[i] += (0.58 * Math.sin(TAU * f * t) + 0.25 * Math.sin(TAU * f * 2 * t) * Math.exp(-t * 6) + 0.1 * Math.sin(TAU * f * 3 * t) * Math.exp(-t * 10)) * env * 0.4;
      }
    });
    save('piano', out);
  }

  // Drums
  {
    const len = Math.floor(SR * 0.42);
    const out = new Float32Array(len);
    const rand = mulberry32(101);
    let phase = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const freq = 70 + 120 * Math.exp(-t * 22);
      phase += (TAU * freq) / SR;
      const body = Math.sin(phase) * Math.exp(-t * 9.0);
      const slap = (rand() * 2 - 1) * Math.exp(-t * 45) * 0.25;
      out[i] = (body * 0.85 + slap) * Math.min(1, t / 0.003);
    }
    save('drums', out);
    save('drum', out.slice()); // backwards alias
  }

  // Guitar (Karplus-Strong plucked warm G-string)
  {
    const len = Math.floor(SR * 0.78);
    const out = new Float32Array(len);
    const notes = [196.0, 246.94, 293.66];
    notes.forEach((f, ni) => {
      const period = Math.max(8, Math.round(SR / f));
      const ring = new Float32Array(period);
      const rand = mulberry32(200 + ni);
      for (let i = 0; i < period; i++) ring[i] = (rand() * 2 - 1) * 0.65;
      const start = Math.floor(ni * 0.04 * SR);
      let idx = 0;
      for (let i = start; i < len; i++) {
        const next = (idx + 1) % period;
        const val = 0.498 * (ring[idx] + ring[next]);
        ring[idx] = val;
        out[i] += val * 0.65 * Math.exp(-((i - start) / SR) * 2.2);
        idx = next;
      }
    });
    save('guitar', out);
  }

  // Flute (gentle breathy vibrato phrase)
  {
    const len = Math.floor(SR * 0.72);
    const out = new Float32Array(len);
    const rand = mulberry32(303);
    let phase = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const baseF = t < 0.34 ? 523.25 : 659.25;
      const vib = 1 + Math.sin(TAU * 5.2 * t) * 0.008;
      phase += (TAU * baseF * vib) / SR;
      const env = Math.sin(Math.min(1, t / 0.06) * Math.PI / 2) * Math.exp(-Math.max(0, t - 0.1) * 2.5);
      const breath = (rand() * 2 - 1) * 0.06;
      out[i] = (0.78 * Math.sin(phase) + 0.16 * Math.sin(2 * phase) + breath) * env;
    }
    save('flute', out);
  }

  // Xylophone
  {
    const len = Math.floor(SR * 0.56);
    const out = new Float32Array(len);
    const notes = [[523.25, 0], [659.25, 0.14]];
    for (const [f, stS] of notes) {
      const st = Math.floor(stS * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        const s = 0.66 * Math.sin(TAU * f * t) * Math.exp(-t * 6.5) + 0.24 * Math.sin(TAU * f * 2.98 * t) * Math.exp(-t * 16);
        out[i] += s * Math.min(1, t / 0.003) * 0.75;
      }
    }
    save('xylophone', out);
  }

  // Bells
  {
    const len = Math.floor(SR * 0.76);
    const out = new Float32Array(len);
    const ring = (f, off) => {
      const st = Math.floor(off * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        out[i] += (0.55 * Math.sin(TAU * f * t) * Math.exp(-t * 4.2) +
          0.26 * Math.sin(TAU * f * 2.01 * t) * Math.exp(-t * 6.5) +
          0.12 * Math.sin(TAU * f * 3.02 * t) * Math.exp(-t * 9.5)) * 0.65;
      }
    };
    ring(880, 0);
    ring(1174.66, 0.16);
    save('bells', out);
    save('bell', out.slice());
  }

  // Tambourine
  {
    const len = Math.floor(SR * 0.44);
    const out = new Float32Array(len);
    const rand = mulberry32(505);
    let prev = 0;
    const hit = (off, amp) => {
      const st = Math.floor(off * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        const n = rand() * 2 - 1;
        const hp = n - 0.78 * prev;
        prev = n;
        const jingle = (Math.sin(TAU * 4200 * t) * 0.2 + Math.sin(TAU * 5300 * t) * 0.15) * Math.exp(-t * 14);
        out[i] += (hp * 0.52 * Math.exp(-t * 13) + jingle) * amp;
      }
    };
    hit(0, 0.9);
    hit(0.12, 0.55);
    save('tambourine', out);
    save('shaker', out.slice());
  }

  // Clap, Beat Tick, Chime Yay
  {
    const len = Math.floor(SR * 0.24);
    const out = new Float32Array(len);
    const rand = mulberry32(606);
    for (const off of [0, 0.012, 0.025]) {
      const st = Math.floor(off * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        out[i] += (rand() * 2 - 1) * Math.exp(-t * 38) * 0.55;
      }
    }
    save('clap', out);
  }
  {
    const len = Math.floor(SR * 0.12);
    const out = new Float32Array(len);
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      out[i] = (0.6 * Math.sin(TAU * 660 * t) + 0.2 * Math.sin(TAU * 1320 * t)) * Math.exp(-t * 36);
    }
    save('beat_tick', out);
  }
  {
    const notes = [[523.25, 0], [659.25, 0.1], [783.99, 0.2], [1046.5, 0.3]];
    const len = Math.floor(SR * 0.68);
    const out = new Float32Array(len);
    for (const [f, s] of notes) {
      const st = Math.floor(s * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        out[i] += (0.5 * Math.sin(TAU * f * t) + 0.16 * Math.sin(TAU * f * 2 * t)) * Math.exp(-t * 6.5) * 0.6;
      }
    }
    save('chime_yay', out);
  }
  // Gentle wrong/try-again soft boop (never harsh!)
  {
    const len = Math.floor(SR * 0.28);
    const out = new Float32Array(len);
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const f = 330 - 60 * t;
      out[i] = Math.sin(TAU * f * t) * Math.exp(-t * 9.5) * 0.55;
    }
    save('soft_try', out);
  }
  return durations;
}

// ---------- ANIMAL SOUND SYNTHESIZERS (10) ----------

function makeAnimalSamples() {
  const durations = {};
  const save = (name, samples) => {
    durations[name] = writeWavMono16(path.join(AUDIO_ANIMALS_DIR, `${name}.wav`), addEnvelope(samples, 0.015, 0.06), 0.68);
  };

  // Elephant: warm playful trumpet swell
  {
    const len = Math.floor(SR * 0.72);
    const out = new Float32Array(len);
    let ph = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const f = 320 + 240 * Math.sin(Math.min(1, t / 0.45) * Math.PI) + Math.sin(TAU * 18 * t) * 18;
      ph += (TAU * f) / SR;
      const env = Math.sin(Math.min(1, t / 0.14) * Math.PI / 2) * Math.exp(-Math.max(0, t - 0.35) * 4.5);
      out[i] = (0.55 * Math.sin(ph) + 0.3 * Math.sin(2 * ph) + 0.15 * Math.sin(3 * ph)) * env;
    }
    save('elephant', out);
  }
  // Lion: friendly low gentle roar
  {
    const len = Math.floor(SR * 0.78);
    const out = new Float32Array(len);
    const rand = mulberry32(701);
    let ph = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const f = 135 - 35 * t + Math.sin(TAU * 24 * t) * 12;
      ph += (TAU * f) / SR;
      const env = Math.sin(Math.min(1, t / 0.16) * Math.PI / 2) * Math.exp(-Math.max(0, t - 0.25) * 3.0);
      const rasp = (rand() * 2 - 1) * 0.28;
      out[i] = (0.5 * Math.sin(ph) + 0.32 * Math.sin(2 * ph) + rasp) * env;
    }
    save('lion', out);
  }
  // Rabbit: cute soft squeak-hop
  {
    const len = Math.floor(SR * 0.46);
    const out = new Float32Array(len);
    for (const off of [0, 0.2]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      for (let i = st; i < Math.min(len, st + Math.floor(0.15 * SR)); i++) {
        const t = (i - st) / SR;
        const f = 780 + 520 * Math.sin(t * 22);
        ph += (TAU * f) / SR;
        out[i] += Math.sin(ph) * Math.sin((t / 0.15) * Math.PI) * 0.7;
      }
    }
    save('rabbit', out);
  }
  // Monkey: playful oo-oo-aa-aa
  {
    const len = Math.floor(SR * 0.68);
    const out = new Float32Array(len);
    const calls = [[0, 480, 620], [0.22, 520, 680], [0.44, 650, 820]];
    for (const [off, f1, f2] of calls) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.17;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = f1 + (f2 - f1) * Math.sin((t / d) * Math.PI);
        ph += (TAU * f) / SR;
        out[i] += (0.65 * Math.sin(ph) + 0.22 * Math.sin(2 * ph)) * Math.sin((t / d) * Math.PI);
      }
    }
    save('monkey', out);
  }
  // Cow: gentle moo
  {
    const len = Math.floor(SR * 0.85);
    const out = new Float32Array(len);
    let ph = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const f = 148 + 26 * Math.sin(Math.min(1, t / 0.5) * Math.PI);
      ph += (TAU * f) / SR;
      const env = Math.sin(Math.min(1, t / 0.15) * Math.PI / 2) * Math.exp(-Math.max(0, t - 0.35) * 3.2);
      out[i] = (0.55 * Math.sin(ph) + 0.28 * Math.sin(2 * ph) + 0.14 * Math.sin(3 * ph)) * env;
    }
    save('cow', out);
  }
  // Cat: friendly meow
  {
    const len = Math.floor(SR * 0.62);
    const out = new Float32Array(len);
    let ph = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const u = t / 0.62;
      const f = 430 + 310 * Math.sin(u * Math.PI) - 120 * u;
      ph += (TAU * f) / SR;
      const env = Math.sin(Math.min(1, t / 0.08) * Math.PI / 2) * Math.sin(Math.min(1, (0.62 - t) / 0.15) * Math.PI / 2);
      out[i] = (0.6 * Math.sin(ph) + 0.26 * Math.sin(2 * ph) + 0.1 * Math.sin(3 * ph)) * env;
    }
    save('cat', out);
  }
  // Dog: happy woof-woof
  {
    const len = Math.floor(SR * 0.56);
    const out = new Float32Array(len);
    const rand = mulberry32(702);
    for (const off of [0, 0.26]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.18;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 310 - 150 * (t / d);
        ph += (TAU * f) / SR;
        const env = Math.min(1, t / 0.015) * Math.exp(-t * 14);
        out[i] += (0.58 * Math.sin(ph) + 0.24 * Math.sin(2 * ph) + (rand() * 2 - 1) * 0.15) * env;
      }
    }
    save('dog', out);
  }
  // Duck: cheerful quack-quack
  {
    const len = Math.floor(SR * 0.56);
    const out = new Float32Array(len);
    for (const off of [0, 0.26]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.18;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 420 - 110 * (t / d) + Math.sin(TAU * 38 * t) * 28;
        ph += (TAU * f) / SR;
        const env = Math.min(1, t / 0.012) * Math.exp(-t * 9.5);
        out[i] += (0.45 * Math.sin(ph) + 0.35 * Math.sin(2 * ph) + 0.2 * Math.sin(3 * ph)) * env;
      }
    }
    save('duck', out);
  }
  // Penguin: cute squeaky honk
  {
    const len = Math.floor(SR * 0.52);
    const out = new Float32Array(len);
    for (const off of [0, 0.24]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.16;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 600 + 260 * Math.sin((t / d) * Math.PI);
        ph += (TAU * f) / SR;
        out[i] += (0.58 * Math.sin(ph) + 0.3 * Math.sin(2 * ph)) * Math.sin((t / d) * Math.PI);
      }
    }
    save('penguin', out);
  }
  // Butterfly: soft sparkly flutter
  {
    const len = Math.floor(SR * 0.55);
    const out = new Float32Array(len);
    const notes = [880, 1046.5, 1174.66, 1318.5];
    notes.forEach((f, idx) => {
      const st = Math.floor(idx * 0.09 * SR);
      for (let i = st; i < len; i++) {
        const t = (i - st) / SR;
        out[i] += Math.sin(TAU * f * t) * Math.exp(-t * 10) * 0.4;
      }
    });
    save('butterfly', out);
  }
  return durations;
}

// ---------- BIRD SOUND SYNTHESIZERS (6) ----------

function makeBirdSamples() {
  const durations = {};
  const save = (name, samples) => {
    durations[name] = writeWavMono16(path.join(AUDIO_BIRDS_DIR, `${name}.wav`), addEnvelope(samples, 0.01, 0.05), 0.66);
  };

  // Parrot: cheerful ascending squawk-whistle
  {
    const len = Math.floor(SR * 0.62);
    const out = new Float32Array(len);
    for (const [off, f1, f2] of [[0, 920, 1520], [0.28, 1080, 1780]]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.22;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = f1 + (f2 - f1) * (t / d) + Math.sin(TAU * 28 * t) * 40;
        ph += (TAU * f) / SR;
        out[i] += (0.55 * Math.sin(ph) + 0.3 * Math.sin(2 * ph)) * Math.sin((t / d) * Math.PI);
      }
    }
    save('parrot', out);
  }
  // Peacock: melodic rising meow-call
  {
    const len = Math.floor(SR * 0.72);
    const out = new Float32Array(len);
    let ph = 0;
    for (let i = 0; i < len; i++) {
      const t = i / SR;
      const u = t / 0.72;
      const f = 680 + 540 * Math.sin(u * Math.PI) + Math.sin(TAU * 16 * t) * 28;
      ph += (TAU * f) / SR;
      out[i] = (0.5 * Math.sin(ph) + 0.3 * Math.sin(2 * ph) + 0.12 * Math.sin(3 * ph)) * Math.sin(u * Math.PI);
    }
    save('peacock', out);
  }
  // Sparrow: lively triple chirp
  {
    const len = Math.floor(SR * 0.52);
    const out = new Float32Array(len);
    for (const off of [0, 0.16, 0.32]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.11;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 1800 + 820 * Math.sin((t / d) * Math.PI);
        ph += (TAU * f) / SR;
        out[i] += Math.sin(ph) * Math.sin((t / d) * Math.PI) * 0.72;
      }
    }
    save('sparrow', out);
  }
  // Crow: friendly kaa-kaa
  {
    const len = Math.floor(SR * 0.62);
    const out = new Float32Array(len);
    const rand = mulberry32(801);
    for (const off of [0, 0.30]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      const d = 0.22;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 480 - 70 * (t / d) + Math.sin(TAU * 55 * t) * 35;
        ph += (TAU * f) / SR;
        out[i] += (0.4 * Math.sin(ph) + 0.32 * Math.sin(2 * ph) + 0.18 * Math.sin(3 * ph) + (rand() * 2 - 1) * 0.08) * Math.sin((t / d) * Math.PI);
      }
    }
    save('crow', out);
  }
  // Owl: warm gentle hoo-hoo
  {
    const len = Math.floor(SR * 0.74);
    const out = new Float32Array(len);
    for (const [off, d, f0] of [[0, 0.24, 392], [0.36, 0.32, 349.23]]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = f0 - 18 * (t / d);
        ph += (TAU * f) / SR;
        out[i] += Math.sin(ph) * Math.sin((t / d) * Math.PI) * 0.85;
      }
    }
    save('owl', out);
  }
  // Pigeon: soft coo-coo
  {
    const len = Math.floor(SR * 0.68);
    const out = new Float32Array(len);
    for (const [off, d] of [[0, 0.20], [0.28, 0.26]]) {
      const st = Math.floor(off * SR);
      let ph = 0;
      for (let i = st; i < Math.min(len, st + Math.floor(d * SR)); i++) {
        const t = (i - st) / SR;
        const f = 310 + 48 * Math.sin(TAU * 11 * t);
        ph += (TAU * f) / SR;
        out[i] += (0.72 * Math.sin(ph) + 0.18 * Math.sin(2 * ph)) * Math.sin((t / d) * Math.PI);
      }
    }
    save('pigeon', out);
  }
  return durations;
}

// ---------- RHYME MELODY ENGINE ----------

function buildLine(text, noteSeq, beatSec, gapSec = 0.22) {
  // noteSeq: array of [word, [[note, beats, bass?], ...]]
  const segments = noteSeq.map(([word, notes]) => ({
    text: word,
    notes: notes.map(([n, beats, bass]) => [n, beats * beatSec, bass]),
  }));
  return { text, segments, gapSec };
}

function renderMelody(scoreLines, introSec = 0.35, outroSec = 0.55, timbre = 'musicbox') {
  let cursorSec = introSec;
  const lineTimings = [];
  const scheduled = [];

  for (const line of scoreLines) {
    const lineStartMs = Math.round(cursorSec * 1000);
    const wordTimings = [];
    for (const seg of line.segments) {
      const wStartMs = Math.round(cursorSec * 1000);
      for (const note of seg.notes) {
        const [name, durSec, bassName] = note;
        scheduled.push({
          freq: NOTE_FREQ[name] || 0,
          bassFreq: bassName ? (NOTE_FREQ[bassName] || 0) : 0,
          startSec: cursorSec,
          durSec,
        });
        cursorSec += durSec;
      }
      wordTimings.push({ text: seg.text, startMs: wStartMs, endMs: Math.round(cursorSec * 1000) });
    }
    lineTimings.push({
      text: line.text,
      startMs: lineStartMs,
      endMs: Math.round(cursorSec * 1000),
      words: wordTimings,
    });
    if (line.gapSec) cursorSec += line.gapSec;
  }

  const totalSamples = Math.ceil((cursorSec + outroSec) * SR);
  const out = new Float32Array(totalSamples);

  for (const ev of scheduled) {
    const startIdx = Math.floor(ev.startSec * SR);
    const playLen = Math.floor((ev.durSec + 0.16) * SR);
    if (ev.freq > 0) {
      for (let i = 0; i < playLen && startIdx + i < totalSamples; i++) {
        const t = i / SR;
        const attack = Math.min(1, t / 0.01);
        const relStart = ev.durSec * 0.85;
        const decay = t < relStart ? Math.exp(-t * 2.1) : Math.exp(-relStart * 2.1) * Math.exp(-(t - relStart) * 9.0);
        let s;
        if (timbre === 'marimba') {
          s = 0.72 * Math.sin(TAU * ev.freq * t) + 0.2 * Math.sin(TAU * ev.freq * 2 * t) * Math.exp(-t * 7);
        } else if (timbre === 'warmbell') {
          s = 0.62 * Math.sin(TAU * ev.freq * t) + 0.22 * Math.sin(TAU * ev.freq * 2 * t) * Math.exp(-t * 4.5);
        } else {
          s = 0.66 * Math.sin(TAU * ev.freq * t) + 0.22 * Math.sin(TAU * ev.freq * 2 * t) * Math.exp(-t * 5.2) + 0.08 * Math.sin(TAU * ev.freq * 3 * t) * Math.exp(-t * 11);
        }
        out[startIdx + i] += s * attack * decay * 0.54;
      }
    }
    if (ev.bassFreq > 0) {
      const bLen = Math.floor(ev.durSec * 1.45 * SR);
      for (let i = 0; i < bLen && startIdx + i < totalSamples; i++) {
        const t = i / SR;
        out[startIdx + i] += Math.sin(TAU * ev.bassFreq * t) * Math.min(1, t / 0.03) * Math.exp(-t * 2.4) * 0.16;
      }
    }
  }

  return { samples: addEnvelope(out, 0.06, 0.35), lineTimings };
}

const b = (bpm) => 60 / bpm;

// ---------- 10 ENGLISH + 10 TAMIL RHYMES ----------

const RHYMES = [
  // === ENGLISH (10) ===
  {
    id: 'en_twinkle', lang: 'en', timbre: 'musicbox', beat: b(92), theme: ['#26386B', '#4B5FA0', '#FFE066', 'star'],
    lines: (bt) => [
      buildLine('Twinkle, twinkle, little star,', [['Twinkle,', [['C5',1,'C4'],['C5',1]]], ['twinkle,', [['G5',1,'C4'],['G5',1]]], ['little', [['A5',1,'F4'],['A5',1]]], ['star,', [['G5',2,'C4']]]], bt),
      buildLine('How I wonder what you are!', [['How', [['F5',1,'F4']]], ['I', [['F5',1]]], ['wonder', [['E5',1,'C4'],['E5',1]]], ['what', [['D5',1,'G3']]], ['you', [['D5',1]]], ['are!', [['C5',2,'C4']]]], bt),
      buildLine('Up above the world so high,', [['Up', [['G5',1,'C4']]], ['above', [['G5',1],['F5',1,'F4']]], ['the', [['F5',1]]], ['world', [['E5',1,'C4']]], ['so', [['E5',1]]], ['high,', [['D5',2,'G3']]]], bt),
      buildLine('Like a diamond in the sky.', [['Like', [['G5',1,'C4']]], ['a', [['G5',1]]], ['diamond', [['F5',1,'F4'],['F5',1]]], ['in', [['E5',1,'C4']]], ['the', [['E5',1]]], ['sky.', [['D5',2,'G3']]]], bt, 0),
    ],
  },
  {
    id: 'en_baa_baa', lang: 'en', timbre: 'marimba', beat: b(96), theme: ['#A8E6CF', '#DCEFC8', '#FFFFFF', 'sheep'],
    lines: (bt) => [
      buildLine('Baa, baa, black sheep,', [['Baa,', [['C5',1,'C4']]], ['baa,', [['C5',1]]], ['black', [['G5',1,'C4']]], ['sheep,', [['G5',1]]]], bt),
      buildLine('Have you any wool?', [['Have', [['A5',0.5,'F4']]], ['you', [['B5',0.5]]], ['any', [['C6',0.5],['A5',0.5]]], ['wool?', [['G5',2,'C4']]]], bt),
      buildLine('Yes sir, yes sir,', [['Yes', [['F5',1,'F4']]], ['sir,', [['F5',1]]], ['yes', [['E5',1,'C4']]], ['sir,', [['E5',1]]]], bt),
      buildLine('Three bags full!', [['Three', [['D5',1,'G3']]], ['bags', [['D5',1]]], ['full!', [['C5',2,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_humpty', lang: 'en', timbre: 'warmbell', beat: b(100), theme: ['#FFD3B6', '#FFAAA5', '#FFF5E1', 'egg'],
    lines: (bt) => [
      buildLine('Humpty Dumpty sat on a wall,', [['Humpty', [['C5',1,'C4'],['E5',0.5]]], ['Dumpty', [['E5',1],['D5',0.5,'G3']]], ['sat', [['C5',0.8]]], ['on', [['D5',0.8]]], ['a', [['E5',0.5]]], ['wall,', [['C5',1.5,'C4']]]], bt),
      buildLine('Humpty Dumpty had a great fall.', [['Humpty', [['E5',1,'C4'],['G5',0.5]]], ['Dumpty', [['G5',1],['F5',0.5,'F4']]], ['had', [['E5',0.8]]], ['a', [['F5',0.6]]], ['great', [['G5',1,'G3']]], ['fall.', [['E5',1.6,'C4']]]], bt),
      buildLine('All the king’s horses and all the king’s men,', [['All', [['A5',0.7,'F4']]], ['the', [['G5',0.5]]], ['king’s', [['F5',0.7]]], ['horses', [['E5',0.7,'C4'],['D5',0.6]]], ['and', [['E5',0.5]]], ['all', [['F5',0.7]]], ['the', [['G5',0.5]]], ['king’s', [['E5',0.6]]], ['men,', [['D5',1.4,'G3']]]], bt),
      buildLine('Couldn’t put Humpty together again!', [['Couldn’t', [['C5',0.7,'C4'],['D5',0.6]]], ['put', [['E5',0.7]]], ['Humpty', [['G5',0.8],['F5',0.6,'F4']]], ['together', [['E5',0.6],['D5',0.6,'G3']]], ['again!', [['C5',2.0,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_jack_jill', lang: 'en', timbre: 'musicbox', beat: b(108), theme: ['#B3E5FC', '#C8E6C9', '#FFE082', 'hill'],
    lines: (bt) => [
      buildLine('Jack and Jill went up the hill,', [['Jack', [['G4',1,'G3']]], ['and', [['A4',0.6]]], ['Jill', [['B4',1,'G3']]], ['went', [['C5',0.7]]], ['up', [['D5',0.8,'D4']]], ['the', [['B4',0.6]]], ['hill,', [['G4',1.6,'G3']]]], bt),
      buildLine('To fetch a pail of water.', [['To', [['A4',0.6,'D4']]], ['fetch', [['B4',0.9]]], ['a', [['C5',0.6]]], ['pail', [['D5',1,'G3']]], ['of', [['B4',0.6]]], ['water.', [['A4',1,'D4'],['G4',1.2]]]], bt),
      buildLine('Jack fell down and broke his crown,', [['Jack', [['D5',1,'G3']]], ['fell', [['E5',0.6]]], ['down', [['D5',0.9]]], ['and', [['C5',0.6,'C4']]], ['broke', [['B4',0.9,'G3']]], ['his', [['A4',0.6]]], ['crown,', [['G4',1.6,'G3']]]], bt),
      buildLine('And Jill came tumbling after!', [['And', [['A4',0.6,'D4']]], ['Jill', [['B4',0.9]]], ['came', [['C5',0.7]]], ['tumbling', [['D5',0.8],['B4',0.6]]], ['after!', [['A4',0.9,'D4'],['G4',1.8,'G3']]]], bt, 0),
    ],
  },
  {
    id: 'en_mary_lamb', lang: 'en', timbre: 'warmbell', beat: b(98), theme: ['#FCE4EC', '#FFF9C4', '#FFFFFF', 'lamb'],
    lines: (bt) => [
      buildLine('Mary had a little lamb,', [['Mary', [['E5',1,'C4'],['D5',1]]], ['had', [['C5',1]]], ['a', [['D5',1]]], ['little', [['E5',1,'C4'],['E5',1]]], ['lamb,', [['E5',2,'C4']]]], bt),
      buildLine('Little lamb, little lamb.', [['Little', [['D5',1,'G3'],['D5',1]]], ['lamb,', [['D5',2]]], ['little', [['E5',1,'C4'],['G5',1]]], ['lamb.', [['G5',2,'C4']]]], bt),
      buildLine('Mary had a little lamb,', [['Mary', [['E5',1,'C4'],['D5',1]]], ['had', [['C5',1]]], ['a', [['D5',1]]], ['little', [['E5',1,'C4'],['E5',1]]], ['lamb,', [['E5',1.5,'C4']]]], bt),
      buildLine('Its fleece was white as snow!', [['Its', [['E5',0.8,'C4']]], ['fleece', [['D5',1,'G3']]], ['was', [['D5',1]]], ['white', [['E5',1,'C4']]], ['as', [['D5',1,'G3']]], ['snow!', [['C5',2.2,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_row_boat', lang: 'en', timbre: 'warmbell', beat: b(104), theme: ['#8ED6F5', '#DFF5FF', '#E59A64', 'boat'],
    lines: (bt) => [
      buildLine('Row, row, row your boat,', [['Row,', [['G4',1.4,'G3']]], ['row,', [['G4',1.4]]], ['row', [['G4',0.9,'G3']]], ['your', [['A4',0.5]]], ['boat,', [['B4',1.5,'G3']]]], bt),
      buildLine('Gently down the stream.', [['Gently', [['B4',0.9,'G3'],['A4',0.5]]], ['down', [['B4',0.9,'C4']]], ['the', [['C5',0.5]]], ['stream.', [['D5',2.4,'G3']]]], bt),
      buildLine('Merrily, merrily, merrily, merrily,', [['Merrily,', [['G5',0.48,'G3'],['G5',0.48],['G5',0.48]]], ['merrily,', [['D5',0.48,'D4'],['D5',0.48],['D5',0.48]]], ['merrily,', [['B4',0.48,'G3'],['B4',0.48],['B4',0.48]]], ['merrily,', [['G4',0.48,'D4'],['G4',0.48],['G4',0.48]]]], bt),
      buildLine('Life is but a dream!', [['Life', [['D5',0.95,'D4']]], ['is', [['C5',0.5]]], ['but', [['B4',0.95,'G3']]], ['a', [['A4',0.5]]], ['dream!', [['G4',2.4,'G3']]]], bt, 0),
    ],
  },
  {
    id: 'en_hickory', lang: 'en', timbre: 'musicbox', beat: b(102), theme: ['#E1BEE7', '#FFF3E0', '#F2B84B', 'clock'],
    lines: (bt) => [
      buildLine('Hickory, dickory, dock!', [['Hickory,', [['E5',0.6,'C4'],['F5',0.5],['G5',0.7]]], ['dickory,', [['G5',0.6,'C4'],['F5',0.5],['E5',0.7]]], ['dock!', [['D5',1.8,'G3']]]], bt),
      buildLine('The mouse ran up the clock.', [['The', [['C5',0.6,'C4']]], ['mouse', [['E5',0.8]]], ['ran', [['G5',0.8,'C4']]], ['up', [['A5',0.7,'F4']]], ['the', [['G5',0.6]]], ['clock.', [['F5',1.7,'G3']]]], bt),
      buildLine('The clock struck one, the mouse ran down,', [['The', [['E5',0.6,'C4']]], ['clock', [['G5',0.7]]], ['struck', [['A5',0.7,'F4']]], ['one,', [['G5',1.2,'C4']]], ['the', [['F5',0.5]]], ['mouse', [['E5',0.7]]], ['ran', [['D5',0.7,'G3']]], ['down,', [['C5',1.4,'C4']]]], bt),
      buildLine('Hickory, dickory, dock!', [['Hickory,', [['E5',0.6,'C4'],['F5',0.5],['G5',0.7]]], ['dickory,', [['F5',0.6,'G3'],['E5',0.5],['D5',0.7]]], ['dock!', [['C5',2.2,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_old_macdonald', lang: 'en', timbre: 'marimba', beat: b(104), theme: ['#DCEDC8', '#FFF59D', '#E87A5D', 'farm'],
    lines: (bt) => [
      buildLine('Old MacDonald had a farm,', [['Old', [['C5',0.9,'C4']]], ['MacDonald', [['C5',0.8],['C5',0.8],['G4',0.8,'G3']]], ['had', [['A4',0.8,'F4']]], ['a', [['A4',0.7]]], ['farm,', [['G4',1.7,'C4']]]], bt),
      buildLine('E-I-E-I-O!', [['E-I-', [['E5',0.8,'C4'],['E5',0.8]]], ['E-I-', [['D5',0.8,'G3'],['D5',0.8]]], ['O!', [['C5',2.1,'C4']]]], bt),
      buildLine('And on his farm he had a duck,', [['And', [['G4',0.6,'C4']]], ['on', [['C5',0.8]]], ['his', [['C5',0.6]]], ['farm', [['C5',0.8]]], ['he', [['G4',0.6,'G3']]], ['had', [['A4',0.8,'F4']]], ['a', [['A4',0.6]]], ['duck,', [['G4',1.5,'C4']]]], bt),
      buildLine('Quack quack! E-I-E-I-O!', [['Quack', [['E5',0.7,'C4']]], ['quack!', [['E5',0.7]]], ['E-I-', [['D5',0.7,'G3'],['D5',0.7]]], ['E-I-O!', [['C5',2.2,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_rain_rain', lang: 'en', timbre: 'musicbox', beat: b(92), theme: ['#90CAF9', '#E3F2FD', '#4FC3F7', 'rain'],
    lines: (bt) => [
      buildLine('Rain, rain, go away,', [['Rain,', [['G5',1,'C4']]], ['rain,', [['E5',1]]], ['go', [['G5',0.7,'C4']]], ['away,', [['G5',0.7],['E5',1.5]]]], bt),
      buildLine('Come again another day.', [['Come', [['G5',0.7,'C4']]], ['again', [['G5',0.6],['E5',0.7]]], ['another', [['A5',0.7,'F4'],['G5',0.6],['G5',0.6]]], ['day.', [['E5',1.8,'C4']]]], bt),
      buildLine('Little children want to play,', [['Little', [['G5',0.7,'C4'],['E5',0.7]]], ['children', [['G5',0.7],['E5',0.7]]], ['want', [['A5',0.8,'F4']]], ['to', [['G5',0.7]]], ['play,', [['E5',1.6,'C4']]]], bt),
      buildLine('Rain, rain, go away!', [['Rain,', [['G5',1,'C4']]], ['rain,', [['E5',1]]], ['go', [['D5',0.8,'G3']]], ['away!', [['C5',2.2,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'en_wheels_bus', lang: 'en', timbre: 'marimba', beat: b(108), theme: ['#FFF176', '#FFE0B2', '#F2B84B', 'bus'],
    lines: (bt) => [
      buildLine('The wheels on the bus go round and round,', [['The', [['C4',0.6,'C3']]], ['wheels', [['F4',0.9,'F3']]], ['on', [['F4',0.5]]], ['the', [['F4',0.5]]], ['bus', [['F4',0.8]]], ['go', [['A4',0.7,'F3']]], ['round', [['C5',0.9,'C4']]], ['and', [['A4',0.6]]], ['round,', [['F4',1.4,'F3']]]], bt),
      buildLine('Round and round, round and round.', [['Round', [['G4',0.8,'C4']]], ['and', [['E4',0.6]]], ['round,', [['C4',1.2,'C3']]], ['round', [['C5',0.8,'C4']]], ['and', [['A4',0.6]]], ['round.', [['F4',1.5,'F3']]]], bt),
      buildLine('The wheels on the bus go round and round,', [['The', [['C4',0.6,'C3']]], ['wheels', [['F4',0.9,'F3']]], ['on', [['F4',0.5]]], ['the', [['F4',0.5]]], ['bus', [['F4',0.8]]], ['go', [['A4',0.7,'F3']]], ['round', [['C5',0.9,'C4']]], ['and', [['A4',0.6]]], ['round,', [['F4',1.3,'F3']]]], bt),
      buildLine('All through the town!', [['All', [['G4',0.8,'C4']]], ['through', [['C4',0.8,'C3']]], ['the', [['E4',0.7]]], ['town!', [['F4',2.2,'F3']]]], bt, 0),
    ],
  },

  // === TAMIL (10) ===
  {
    id: 'ta_nila_nila', lang: 'ta', timbre: 'musicbox', beat: b(86), theme: ['#3F3D73', '#7E6FAE', '#FFF8DC', 'moon'],
    lines: (bt) => [
      buildLine('நிலா நிலா ஓடி வா,', [['நிலா', [['D5',0.9,'D4'],['E5',0.9]]], ['நிலா', [['F5',0.9,'D4'],['E5',0.9]]], ['ஓடி', [['D5',0.85,'A3'],['A4',0.85]]], ['வா,', [['D5',1.8,'D4']]]], bt),
      buildLine('நில்லாமல் ஓடி வா.', [['நில்லாமல்', [['E5',0.75,'A3'],['F5',0.75],['G5',0.9]]], ['ஓடி', [['F5',0.85,'D4'],['E5',0.85]]], ['வா.', [['D5',1.9,'D4']]]], bt),
      buildLine('மலை மீது ஏறி வா,', [['மலை', [['A4',0.9,'A3'],['D5',0.9]]], ['மீது', [['E5',0.9,'D4'],['F5',0.9]]], ['ஏறி', [['G5',0.9,'G3'],['F5',0.85]]], ['வா,', [['E5',1.7,'A3']]]], bt),
      buildLine('மல்லிகைப் பூ கொண்டு வா!', [['மல்லிகைப்', [['F5',0.7,'D4'],['E5',0.7],['D5',0.75]]], ['பூ', [['E5',0.95,'A3']]], ['கொண்டு', [['C5',0.8,'A3'],['A4',0.8]]], ['வா!', [['D5',2.2,'D4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_aanai_aanai', lang: 'ta', timbre: 'marimba', beat: b(88), theme: ['#C8E6C9', '#FFF3E0', '#78909C', 'elephant'],
    lines: (bt) => [
      buildLine('ஆனை ஆனை அழகர் யானை,', [['ஆனை', [['C5',1,'C4'],['E5',0.9]]], ['ஆனை', [['G5',1,'C4'],['E5',0.9]]], ['அழகர்', [['F5',0.9,'F4'],['E5',0.85]]], ['யானை,', [['D5',1.2,'G3'],['C5',1]]]], bt),
      buildLine('அசைந்து வரும் பெரிய யானை.', [['அசைந்து', [['D5',0.85,'G3'],['E5',0.85],['F5',0.85]]], ['வரும்', [['E5',0.85,'C4'],['D5',0.85]]], ['பெரிய', [['C5',0.8,'C4'],['D5',0.8]]], ['யானை.', [['E5',1.5,'C4']]]], bt),
      buildLine('காதைப் பார் முறம் போல,', [['காதைப்', [['G5',0.9,'C4'],['A5',0.9]]], ['பார்', [['G5',1.1,'C4']]], ['முறம்', [['F5',0.9,'F4'],['E5',0.85]]], ['போல,', [['D5',1.6,'G3']]]], bt),
      buildLine('கால்களைப் பார் தூண் போல!', [['கால்களைப்', [['E5',0.8,'C4'],['F5',0.8],['G5',0.8]]], ['பார்', [['F5',1.0,'F4']]], ['தூண்', [['E5',0.9,'C4'],['D5',0.8]]], ['போல!', [['C5',2.1,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_kai_veesamma', lang: 'ta', timbre: 'marimba', beat: b(94), theme: ['#AEE7E1', '#FFF3D4', '#FF8A65', 'party'],
    lines: (bt) => [
      buildLine('கை வீசம்மா கை வீசு,', [['கை', [['G4',0.9,'G3']]], ['வீசம்மா', [['A4',0.7],['B4',0.8],['D5',0.85]]], ['கை', [['B4',0.8,'G3']]], ['வீசு,', [['A4',0.75],['G4',1.5]]]], bt),
      buildLine('கடைக்குப் போகலாம் கை வீசு.', [['கடைக்குப்', [['A4',0.75,'D4'],['B4',0.7],['C5',0.75]]], ['போகலாம்', [['D5',0.85,'G3'],['B4',0.75],['A4',0.7]]], ['கை', [['B4',0.75,'D4']]], ['வீசு.', [['A4',0.7],['G4',1.6,'G3']]]], bt),
      buildLine('மிட்டாய் வாங்கலாம் கை வீசு,', [['மிட்டாய்', [['D5',0.9,'G3'],['E5',0.85]]], ['வாங்கலாம்', [['D5',0.8,'D4'],['C5',0.75],['B4',0.8]]], ['கை', [['A4',0.8,'D4']]], ['வீசு,', [['B4',0.75],['A4',1.4]]]], bt),
      buildLine('மெதுவாய்த் தின்னலாம் கை வீசு!', [['மெதுவாய்த்', [['G4',0.75,'G3'],['A4',0.7],['B4',0.8]]], ['தின்னலாம்', [['C5',0.8,'C4'],['B4',0.75],['A4',0.7]]], ['கை', [['B4',0.8,'D4']]], ['வீசு!', [['A4',0.75],['G4',2.0,'G3']]]], bt, 0),
    ],
  },
  {
    id: 'ta_mazhaiye', lang: 'ta', timbre: 'musicbox', beat: b(90), theme: ['#81D4FA', '#E1F5FE', '#29B6F6', 'rain'],
    lines: (bt) => [
      buildLine('மழையே மழையே வா வா,', [['மழையே', [['G5',0.8,'C4'],['F5',0.8],['E5',0.9]]], ['மழையே', [['F5',0.8,'F4'],['E5',0.8],['D5',0.9]]], ['வா', [['E5',1,'C4']]], ['வா,', [['G5',1.5,'C4']]]], bt),
      buildLine('மல்லிகைப் பூப் போல வா.', [['மல்லிகைப்', [['A5',0.75,'F4'],['G5',0.75],['F5',0.75]]], ['பூப்', [['E5',0.95,'C4']]], ['போல', [['D5',0.85,'G3'],['E5',0.85]]], ['வா.', [['C5',1.8,'C4']]]], bt),
      buildLine('சின்னக் குளம் நிறைய வா,', [['சின்னக்', [['C5',0.85,'C4'],['D5',0.85]]], ['குளம்', [['E5',0.85,'C4'],['F5',0.85]]], ['நிறைய', [['G5',0.85,'C4'],['F5',0.85]]], ['வா,', [['E5',1.5,'C4']]]], bt),
      buildLine('மகிழ்ச்சியுடன் ஆடலாம் வா!', [['மகிழ்ச்சியுடன்', [['F5',0.6,'F4'],['E5',0.6],['D5',0.7],['E5',0.7]]], ['ஆடலாம்', [['D5',0.8,'G3'],['C5',0.8]]], ['வா!', [['C5',2.1,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_kaakkaa', lang: 'ta', timbre: 'warmbell', beat: b(94), theme: ['#FFE0B2', '#FFF8E1', '#37474F', 'bird'],
    lines: (bt) => [
      buildLine('காக்கா காக்கா கரைந்திடு,', [['காக்கா', [['E5',1,'C4'],['E5',1]]], ['காக்கா', [['G5',1,'C4'],['G5',1]]], ['கரைந்திடு,', [['A5',0.8,'F4'],['G5',0.8],['E5',1.3]]]], bt),
      buildLine('கண்ணா வா என்று அழைத்திடு.', [['கண்ணா', [['F5',0.9,'F4'],['E5',0.9]]], ['வா', [['D5',1,'G3']]], ['என்று', [['E5',0.8,'C4'],['D5',0.8]]], ['அழைத்திடு.', [['C5',1.2,'C4'],['D5',0.9]]]], bt),
      buildLine('சின்ன வடை எடுத்து வா,', [['சின்ன', [['G5',0.85,'C4'],['E5',0.85]]], ['வடை', [['F5',0.85,'F4'],['D5',0.85]]], ['எடுத்து', [['E5',0.8,'C4'],['F5',0.8]]], ['வா,', [['G5',1.4,'C4']]]], bt),
      buildLine('நண்பர்களோடு பகிர்ந்து உண்!', [['நண்பர்களோடு', [['A5',0.65,'F4'],['G5',0.65],['F5',0.65],['E5',0.75]]], ['பகிர்ந்து', [['D5',0.85,'G3'],['E5',0.8]]], ['உண்!', [['C5',2.1,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_amma_inge', lang: 'ta', timbre: 'musicbox', beat: b(88), theme: ['#F8BBD0', '#FCE4EC', '#F48FB1', 'heart'],
    lines: (bt) => [
      buildLine('அம்மா இங்கே வா வா,', [['அம்மா', [['C5',1,'C4'],['E5',1]]], ['இங்கே', [['G5',0.9,'C4'],['F5',0.9]]], ['வா', [['E5',1.1,'C4']]], ['வா,', [['G5',1.6,'C4']]]], bt),
      buildLine('ஆசை முத்தம் தா தா.', [['ஆசை', [['A5',0.9,'F4'],['G5',0.9]]], ['முத்தம்', [['F5',0.9,'F4'],['E5',0.9]]], ['தா', [['D5',1.1,'G3']]], ['தா.', [['C5',1.8,'C4']]]], bt),
      buildLine('இலையில் சோறு போட்டு,', [['இலையில்', [['D5',0.8,'G3'],['E5',0.8],['F5',0.8]]], ['சோறு', [['G5',0.9,'C4'],['F5',0.9]]], ['போட்டு,', [['E5',1.0,'C4'],['D5',1.0]]]], bt),
      buildLine('ஈயைத் தூர ஓட்டு!', [['ஈயைத்', [['E5',0.9,'C4'],['D5',0.85]]], ['தூர', [['C5',0.85,'C4'],['D5',0.85]]], ['ஓட்டு!', [['E5',1.0,'C4'],['C5',1.9,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_saainthaadamma', lang: 'ta', timbre: 'warmbell', beat: b(90), theme: ['#D1C4E9', '#FFFDE7', '#7E57C2', 'swing'],
    lines: (bt) => [
      buildLine('சாய்ந்தாடம்மா சாய்ந்தாடு,', [['சாய்ந்தாடம்மா', [['G4',0.8,'G3'],['A4',0.8],['B4',0.8],['C5',0.9]]], ['சாய்ந்தாடு,', [['D5',0.9,'G3'],['B4',0.9],['G4',1.4]]]], bt),
      buildLine('சாயக் கிளியே சாய்ந்தாடு.', [['சாயக்', [['C5',0.9,'C4'],['B4',0.85]]], ['கிளியே', [['A4',0.85,'D4'],['B4',0.85]]], ['சாய்ந்தாடு.', [['C5',0.9,'C4'],['A4',0.85],['G4',1.5,'G3']]]], bt),
      buildLine('பூங்காற்றில் மெல்ல ஆடு,', [['பூங்காற்றில்', [['D5',0.85,'G3'],['E5',0.85],['D5',0.85]]], ['மெல்ல', [['C5',0.85,'C4'],['B4',0.85]]], ['ஆடு,', [['A4',1.7,'D4']]]], bt),
      buildLine('பாட்டுப் பாடி மகிழ்ந்தாடு!', [['பாட்டுப்', [['B4',0.85,'G3'],['C5',0.85]]], ['பாடி', [['D5',0.85,'G3'],['B4',0.85]]], ['மகிழ்ந்தாடு!', [['A4',0.9,'D4'],['G4',2.1,'G3']]]], bt, 0),
    ],
  },
  {
    id: 'ta_dosaiyamma', lang: 'ta', timbre: 'marimba', beat: b(98), theme: ['#FFCC80', '#FFF8E1', '#D9644A', 'dosa'],
    lines: (bt) => [
      buildLine('தோசையம்மா தோசை,', [['தோசையம்மா', [['D5',0.8,'D4'],['E5',0.8],['F5',0.8],['E5',0.8]]], ['தோசை,', [['D5',1.0,'D4'],['A4',1.3]]]], bt),
      buildLine('அம்மா சுட்ட தோசை.', [['அம்மா', [['E5',0.85,'A3'],['F5',0.85]]], ['சுட்ட', [['G5',0.85,'G3'],['F5',0.85]]], ['தோசை.', [['E5',1.0,'A3'],['D5',1.5,'D4']]]], bt),
      buildLine('அரிசி மாவு உளுந்து மாவு,', [['அரிசி', [['F5',0.7,'D4'],['G5',0.7]]], ['மாவு', [['A5',0.8,'F4'],['G5',0.7]]], ['உளுந்து', [['F5',0.7,'D4'],['E5',0.7]]], ['மாவு,', [['D5',1.3,'D4']]]], bt),
      buildLine('கலந்து சுட்ட தோசை!', [['கலந்து', [['E5',0.8,'A3'],['F5',0.8]]], ['சுட்ட', [['E5',0.8,'A3'],['C5',0.8]]], ['தோசை!', [['D5',2.2,'D4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_pattam', lang: 'ta', timbre: 'musicbox', beat: b(96), theme: ['#80DEEA', '#FFF9C4', '#FF7043', 'kite'],
    lines: (bt) => [
      buildLine('பட்டம் பட்டம் பறக்குது,', [['பட்டம்', [['C5',0.9,'C4'],['E5',0.9]]], ['பட்டம்', [['G5',0.9,'C4'],['E5',0.9]]], ['பறக்குது,', [['A5',0.8,'F4'],['G5',0.8],['E5',1.3]]]], bt),
      buildLine('வானில் உயரே மிதக்குது.', [['வானில்', [['F5',0.9,'F4'],['E5',0.9]]], ['உயரே', [['D5',0.85,'G3'],['E5',0.85]]], ['மிதக்குது.', [['F5',0.8,'F4'],['D5',0.8],['C5',1.5,'C4']]]], bt),
      buildLine('வண்ண வால்கள் ஆடுது,', [['வண்ண', [['G5',0.9,'C4'],['A5',0.9]]], ['வால்கள்', [['G5',0.9,'C4'],['F5',0.9]]], ['ஆடுது,', [['E5',0.85,'C4'],['D5',0.85],['E5',1.2]]]], bt),
      buildLine('காற்றில் மகிழ்ந்து பாடுது!', [['காற்றில்', [['F5',0.85,'F4'],['G5',0.85]]], ['மகிழ்ந்து', [['A5',0.8,'F4'],['G5',0.8]]], ['பாடுது!', [['E5',0.85,'C4'],['C5',2.0,'C4']]]], bt, 0),
    ],
  },
  {
    id: 'ta_poonaikku_meesai', lang: 'ta', timbre: 'warmbell', beat: b(96), theme: ['#E0F2F1', '#FFF3E0', '#8D6E63', 'cat'],
    lines: (bt) => [
      buildLine('பூனைக்கு மீசை இருக்குது,', [['பூனைக்கு', [['G4',0.8,'G3'],['B4',0.8],['D5',0.85]]], ['மீசை', [['E5',0.9,'C4'],['D5',0.85]]], ['இருக்குது,', [['B4',0.8,'G3'],['A4',0.8],['G4',1.2]]]], bt),
      buildLine('மியாவ் மியாவ் என்று கத்துது.', [['மியாவ்', [['D5',0.9,'G3']]], ['மியாவ்', [['E5',0.9,'C4']]], ['என்று', [['D5',0.8,'G3'],['C5',0.8]]], ['கத்துது.', [['B4',0.8,'G3'],['A4',0.8],['G4',1.4]]]], bt),
      buildLine('பால் கிண்ணம் பார்த்ததும் ஓடி வரும்,', [['பால்', [['G4',0.8,'G3']]], ['கிண்ணம்', [['A4',0.8],['B4',0.8]]], ['பார்த்ததும்', [['C5',0.8,'C4'],['D5',0.8]]], ['ஓடி', [['E5',0.8,'C4'],['D5',0.8]]], ['வரும்,', [['C5',1.2,'C4']]]], bt),
      buildLine('மெல்ல மெதுவாய் நடித்து வரும்!', [['மெல்ல', [['D5',0.8,'G3'],['C5',0.8]]], ['மெதுவாய்', [['B4',0.8,'G3'],['A4',0.8]]], ['நடித்து', [['B4',0.8,'G3'],['A4',0.8]]], ['வரும்!', [['G4',2.1,'G3']]]], bt, 0),
    ],
  },
];

// ---------- PNG COVER GENERATOR ----------

function crc32(buf) {
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    crc ^= buf[i];
    for (let j = 0; j < 8; j++) crc = (crc >>> 1) ^ (crc & 1 ? 0xedb88320 : 0);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function pngChunk(type, data) {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length, 0);
  const tBuf = Buffer.from(type, 'ascii');
  const cBuf = Buffer.alloc(4); cBuf.writeUInt32BE(crc32(Buffer.concat([tBuf, data])), 0);
  return Buffer.concat([len, tBuf, data, cBuf]);
}

function drawCover(filePath, topHex, botHex, accentHex, motif) {
  const W = 400, H = 260;
  const px = new Uint8Array(W * H * 4);
  const hex = (c) => [parseInt(c.slice(1,3),16), parseInt(c.slice(3,5),16), parseInt(c.slice(5,7),16)];
  const blend = (x, y, r, g, bl, a = 1) => {
    const ix = Math.round(x), iy = Math.round(y);
    if (ix < 0 || ix >= W || iy < 0 || iy >= H || a <= 0) return;
    const i = (iy * W + ix) * 4, inv = 1 - a;
    px[i] = Math.round(r * a + px[i] * inv);
    px[i+1] = Math.round(g * a + px[i+1] * inv);
    px[i+2] = Math.round(bl * a + px[i+2] * inv);
    px[i+3] = 255;
  };
  const top = hex(topHex), bot = hex(botHex);
  for (let y = 0; y < H; y++) {
    const f = y / (H - 1);
    const r = Math.round(top[0] + (bot[0] - top[0]) * f);
    const g = Math.round(top[1] + (bot[1] - top[1]) * f);
    const bl = Math.round(top[2] + (bot[2] - top[2]) * f);
    for (let x = 0; x < W; x++) {
      const i = (y * W + x) * 4;
      px[i] = r; px[i+1] = g; px[i+2] = bl; px[i+3] = 255;
    }
  }
  const circle = (cx, cy, rad, c, a = 1) => {
    const [r, g, bl] = hex(c);
    for (let y = Math.max(0, Math.floor(cy - rad - 1)); y <= Math.min(H - 1, Math.ceil(cy + rad + 1)); y++) {
      for (let x = Math.max(0, Math.floor(cx - rad - 1)); x <= Math.min(W - 1, Math.ceil(cx + rad + 1)); x++) {
        const d = Math.hypot(x - cx, y - cy) - rad;
        if (d < 1) blend(x, y, r, g, bl, (d <= 0 ? 1 : 1 - d) * a);
      }
    }
  };
  const rect = (x0, y0, rw, rh, c, a = 1) => {
    const [r, g, bl] = hex(c);
    for (let y = Math.max(0, Math.floor(y0)); y < Math.min(H, Math.ceil(y0 + rh)); y++) {
      for (let x = Math.max(0, Math.floor(x0)); x < Math.min(W, Math.ceil(x0 + rw)); x++) blend(x, y, r, g, bl, a);
    }
  };
  const note = (x, y, s, c) => {
    circle(x, y, 8 * s, c);
    rect(x + 5 * s, y - 28 * s, 4 * s, 28 * s, c);
    rect(x + 5 * s, y - 28 * s, 14 * s, 6 * s, c);
  };
  const smile = (cx, cy, rad, c) => {
    const [r, g, bl] = hex(c);
    for (let a = 0.2 * Math.PI; a <= 0.8 * Math.PI; a += 0.02) {
      const px0 = cx + Math.cos(a) * rad, py0 = cy + Math.sin(a) * rad;
      for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) if (dx*dx+dy*dy <= 4) blend(px0+dx, py0+dy, r, g, bl, 1);
    }
  };

  // Gentle hills & decorative bokeh
  circle(65, 58, 42, '#FFFFFF', 0.22);
  circle(335, 72, 48, '#FFFFFF', 0.20);
  circle(110, 275, 165, '#4A7C59', 0.22);
  circle(300, 282, 175, '#2E8B8A', 0.18);

  // Cute central glowing badge/character motif
  circle(200, 128, 76, '#FFFFFF', 0.25);
  circle(200, 128, 56, accentHex, 0.96);
  if (motif === 'rain') {
    circle(172, 108, 22, '#FFFFFF', 0.95);
    circle(200, 96, 28, '#FFFFFF', 0.95);
    circle(228, 108, 22, '#FFFFFF', 0.95);
    rect(170, 108, 60, 22, '#FFFFFF', 0.95);
    for (const dx of [-24, -4, 16, 32]) { circle(200 + dx, 152, 5, '#0288D1', 0.9); circle(200 + dx - 8, 170, 5, '#0288D1', 0.9); }
  } else if (motif === 'bus') {
    rect(134, 104, 132, 62, '#FBC02D');
    rect(144, 114, 34, 24, '#B3E5FC');
    rect(184, 114, 34, 24, '#B3E5FC');
    rect(224, 114, 32, 24, '#B3E5FC');
    circle(162, 168, 16, '#37474F');
    circle(238, 168, 16, '#37474F');
    circle(162, 168, 6, '#CFD8DC');
    circle(238, 168, 6, '#CFD8DC');
  } else if (motif === 'kite') {
    for (let dy = -48; dy <= 48; dy++) {
      const half = (48 - Math.abs(dy)) * 0.85;
      rect(200 - half, 116 + dy, half * 2, 1, dy < 0 ? '#FF7043' : '#FDD835');
    }
    circle(200, 180, 7, '#EC407A'); circle(188, 198, 6, '#26A69A'); circle(206, 214, 6, '#AB47BC');
  } else {
    // Cheerful smiling face representing star/moon/animal friend
    circle(182, 120, 5, '#263238');
    circle(218, 120, 5, '#263238');
    circle(172, 132, 6, '#FFAB91', 0.72);
    circle(228, 132, 6, '#FFAB91', 0.72);
    smile(200, 130, 15, '#263238');
  }
  note(94, 168, 0.9, '#FFFFFF');
  note(304, 154, 0.85, '#FFE082');

  const raw = Buffer.alloc((W * 4 + 1) * H);
  for (let y = 0; y < H; y++) {
    raw[y * (W * 4 + 1)] = 0;
    Buffer.from(px.buffer, y * W * 4, W * 4).copy(raw, y * (W * 4 + 1) + 1);
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(W, 0); ihdr.writeUInt32BE(H, 4); ihdr[8] = 8; ihdr[9] = 6;
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const png = Buffer.concat([sig, pngChunk('IHDR', ihdr), pngChunk('IDAT', zlib.deflateSync(raw, { level: 9 })), pngChunk('IEND', Buffer.alloc(0))]);
  fs.writeFileSync(filePath, png);
}

// ---------- RUN GENERATION ----------

const instDurations = makeInstrumentSamples();
const animalDurations = makeAnimalSamples();
const birdDurations = makeBirdSamples();

const timingManifest = {
  generatedBy: 'tool/generate_assets.mjs',
  sampleRateHz: SR,
  note: 'Original instrumental melody WAVs synthesized from independent scores for all 20 rhymes (10 English + 10 Tamil). Karaoke timings match actual WAV durations exactly.',
  instruments: instDurations,
  animals: animalDurations,
  birds: birdDurations,
  rhymes: {},
};

for (const def of RHYMES) {
  const { samples, lineTimings } = renderMelody(def.lines(def.beat), 0.35, 0.55, def.timbre);
  const actualDurationMs = writeWavMono16(path.join(AUDIO_RHYMES_DIR, `${def.id}.wav`), samples);
  timingManifest.rhymes[def.id] = {
    language: def.lang,
    audioAsset: `audio/rhymes/${def.id}.wav`,
    durationMs: actualDurationMs,
    lines: lineTimings,
  };
  const [topHex, botHex, accentHex, motif] = def.theme;
  drawCover(path.join(IMAGES_DIR, `${def.id}.png`), topHex, botHex, accentHex, motif);
}

fs.writeFileSync(path.join(DATA_DIR, 'rhyme_timings.json'), JSON.stringify(timingManifest, null, 2));

const attributions = {
  version: '2.0.0',
  audioDisclosure: 'All 20 rhyme tracks (10 English + 10 Tamil), 7+ instrument samples, 10 animal sounds, and 6 bird calls are original gentle PCM WAV files synthesized locally via tool/generate_assets.mjs (CC0 / Project Authors). Zero copyrighted recordings are used. Real sung vocals (especially native Tamil voice recordings) are recommended as a future upgrade.',
  items: [
    {
      id: 'english_rhymes',
      title: '10 English Nursery Rhymes',
      category: 'rhymes',
      lyricSource: 'Public Domain traditional English rhymes (Twinkle, Baa Baa, Humpty Dumpty, Jack & Jill, Mary Had a Little Lamb, Row Your Boat, Hickory Dickory Dock, Old MacDonald, Rain Rain Go Away, Wheels on the Bus)',
      audioSource: 'Original gentle instrumental melody WAVs (CC0, tool/generate_assets.mjs)',
      illustrationSource: 'Original pastel geometric thumbnails (CC0, tool/generate_assets.mjs)',
      reviewStatus: 'Public domain lyrics verified; instrumental audio only',
    },
    {
      id: 'tamil_rhymes',
      title: '10 Tamil Nursery Rhymes',
      category: 'rhymes',
      lyricSource: 'Traditional Tamil nursery rhymes (நிலா நிலா ஓடி வா, ஆனை ஆனை அழகர் யானை, கை வீசம்மா கை வீசு, மழையே மழையே வா வா, காக்கா காக்கா, அம்மா இங்கே வா வா, சாய்ந்தாடம்மா சாய்ந்தாடு, தோசையம்மா தோசை, பட்டம் பட்டம், பூனைக்கு மீசை)',
      audioSource: 'Original gentle instrumental melody WAVs (CC0, tool/generate_assets.mjs)',
      illustrationSource: 'Original pastel geometric thumbnails (CC0, tool/generate_assets.mjs)',
      reviewStatus: 'Native Tamil speaker review & vocal recording recommended before publishing',
    },
    {
      id: 'sfx_collection',
      title: 'Instruments (7+), Animals (10), Birds (6)',
      category: 'audio',
      lyricSource: 'N/A',
      audioSource: 'Original synthesized toddler-safe WAVs peak-capped <= 0.72 (CC0, tool/generate_assets.mjs)',
      illustrationSource: 'Original Flutter CustomPainter vector characters & illustrations',
      reviewStatus: 'Complete & verified offline',
    },
    {
      id: 'noto_sans_tamil',
      title: 'Noto Sans Tamil Font (Regular, Medium, Bold)',
      category: 'font',
      lyricSource: 'Google / Noto Fonts Project',
      audioSource: 'N/A',
      illustrationSource: 'SIL Open Font License 1.1 (assets/fonts/NotoSansTamil-OFL.txt)',
      reviewStatus: 'License bundled offline',
    },
  ],
};

fs.writeFileSync(path.join(DATA_DIR, 'attributions.json'), JSON.stringify(attributions, null, 2));

console.log('Generated rhymes:', Object.keys(timingManifest.rhymes).length);
console.log('Generated instruments:', Object.keys(instDurations).length);
console.log('Generated animals:', Object.keys(animalDurations).length);
console.log('Generated birds:', Object.keys(birdDurations).length);
