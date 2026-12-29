// usage: node scripts/get_assets.mjs     Files already there are checked, not fetched again.
// Fetches the 20 CC0 assets from Poly Haven into the assets folder of the act that uses them, one folder each, and checks every file's md5.
import fs from 'fs'; import path from 'path'; import crypto from 'crypto';
const game = path.join(import.meta.dirname, "../game"), UA = { headers: { 'User-Agent': 'asset-browser/1.0' } };
const TWO = ['metal_plate','metal_plate_02','blue_metal_plate','rust_coarse_01','plaster_grey_04','hessian_380'];
const T = ['aerial_grass_rock','forest_ground_04','rock_face_03','brown_mud_03','castle_wall_slates','stone_tiles_02','weathered_brown_planks', ...TWO];
const M = { fir_sapling_medium:'1k', grass_medium_01:'1k', grass_medium_02:'2k', fern_02:'1k', rock_moss_set_01:'2k', boulder_01:'1k' };
const H = ['kloofendal_48d_partly_cloudy_puresky'];
const jobs = [];
const add = (n, rel, f) => { const root = path.join(game, TWO.includes(n) ? 'act_two' : 'act_one', 'assets'), p = path.resolve(root, n, rel); if (!p.startsWith(path.resolve(root, n) + path.sep) || new URL(f.url).hostname !== 'dl.polyhaven.org') throw new Error('unexpected ' + rel + ' ' + f.url); jobs.push({ p, f }); };
await Promise.all([...T, ...Object.keys(M), ...H].map(async n => {
  const f = await (await fetch('https://api.polyhaven.com/files/' + n, UA)).json();
  if (T.includes(n)) for (const k of ['Diffuse','nor_gl','arm']) add(n, k.toLowerCase() + '.jpg', f[k]['2k'].jpg);
  else if (M[n]) { const g = f.gltf[M[n]].gltf; add(n, n + '.gltf', g); for (const [k, v] of Object.entries(g.include)) add(n, k, v); }
  else add(n, 'sky.hdr', f.hdri['2k'].hdr);
}));
let bytes = 0, bad = 0;
const work = async () => { for (let j; (j = jobs.pop());) {
  if (!fs.existsSync(j.p)) { const b = Buffer.from(await (await fetch(j.f.url, UA)).arrayBuffer()); fs.mkdirSync(path.dirname(j.p), { recursive: true }); fs.writeFileSync(j.p, b); }
  const b = fs.readFileSync(j.p); bytes += b.length;
  if (crypto.createHash('md5').update(b).digest('hex') !== j.f.md5) { bad++; console.log('BAD', j.p); } } };
await Promise.all([1,2,3,4,5,6].map(work));
console.log((bytes / 1048576).toFixed(1) + ' MB, bad files: ' + bad);
