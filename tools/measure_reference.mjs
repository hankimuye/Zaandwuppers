// Optional offline scale comparison. Run node tools/measure_reference.mjs /path/to/bsp
import {readFileSync} from "node:fs";
import {join} from "node:path";

function measure(bytes, step) {
  // Quake BSP29. Static world model 0. Check hull 1 support and hull 0 contents.
  const data = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const i32 = at => data.getInt32(at, true);
  const f32 = at => data.getFloat32(at, true);
  if (i32(0) !== 29) throw Error("Expected a BSP29 file");
  const offset = lump => i32(4 + 8 * lump);
  const count = (lump, stride) => i32(8 + 8 * lump) / stride;
  const w = offset(14);
  const root = i32(w + 40); // hull 1
  const planes = Array.from({length: count(1, 20)}, (_, i) => {
    const p = offset(1) + 20 * i;
    return {x:f32(p), y:f32(p+4), z:f32(p+8), d:f32(p+12)};
  });
  const nodes = Array.from({length: count(9, 8)}, (_, i) => {
    const c = offset(9) + i * 8;
    return {plane:planes[i32(c)], front:data.getInt16(c+4, true), back:data.getInt16(c+6, true)};
  });
  let cells = 0, previous, x, y;
  function isAir(z) {
    let index = i32(w + 36);
    for (let depth = 0; index >= 0; depth++) {
      if (depth > 512) throw Error("Bad node tree");
      const at = offset(5) + index * 24;
      const p = planes[i32(at)];
      const front = p.x*x + p.y*y + p.z*z >= p.d;
      index = data.getInt16(at + (front ? 4 : 6), true);
    }
    return i32(offset(10) + (-1 - index) * 28) === -1;
  }
  function sweep(index, bottom, top, normalZ, depth) {
    if (depth > 512) throw Error("Bad clip tree");
    if (index < 0) {
      // Solid (-2) below, air (-1) above. Count the horizontal projection.
      if (previous === -2 && index === -1 && normalZ > 0.7 &&
          isAir(bottom + 0.05) && isAir(bottom - 23.95)) cells++;
      previous = index;
      return;
    }
    const {plane:p, front, back} = nodes[index];
    const d = p.d - p.x * x - p.y * y;
    if (p.z === 0) {
      sweep(d <= 0 ? front : back, bottom, top, normalZ, depth + 1);
      return;
    }
    const height = d / p.z;
    const below = p.z > 0 ? back : front, above = p.z > 0 ? front : back;
    if (height <= bottom || height >= top) {
      sweep(height <= bottom ? above : below, bottom, top, normalZ, depth + 1);
    } else {
      sweep(below, bottom, height, normalZ, depth + 1);
      sweep(above, height, top, Math.abs(p.z), depth + 1);
    }
  }
  const start = min => (Math.floor(min / step) + 0.5) * step;
  const minZ = f32(w + 8) - 64, maxZ = f32(w + 20) + 64;
  for (x = start(f32(w)); x < f32(w + 12); x += step) {
    for (y = start(f32(w+4)); y < f32(w+16); y += step) {
      previous = 0;
      sweep(root, minZ, maxZ, 0, 0);
    }
  }
  return cells * step * step;
}

const directory = process.argv[2];
if (!directory) throw Error("Supply the local BSP directory");
const totals = [0, 0];
let maps = 0;
for (const [index, count] of [8, 7, 7, 8].entries()) {
  for (let i = 1; i <= count; i++) {
    const id = "e" + (index + 1) + "m" + i;
    const data = readFileSync(join(directory, id + ".bsp"));
    const areas = [8, 4].map(step => measure(data, step));
    console.log(id, ...areas);
    areas.forEach((area, j) => totals[j] += area);
    maps++;
  }
}
console.log("Mean at 8 and 4 units", ...totals.map(t => t / maps));
console.log("Twice the mean at 4 units (m²)", 2 * totals[1] / maps * (1.80 / 56) ** 2);
