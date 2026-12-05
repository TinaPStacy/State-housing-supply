export type HistoryRow = {
  state_fips: string; period: number; value: number;
  outcome: string; source: string; quality_flag: string;
};
export type ProjectionRow = {
  state_fips: string; scenario: string; implementation_year: number;
  period: number; estimate: number; lower: number; upper: number;
  model_version: string; status: string;
};
export const scenarios = [
  { id: 'missing_middle', name: 'Missing middle',
    color: 'var(--reform-missing-middle)',
    detail: 'Allow 2–6 homes on single-family parcels.' },
  { id: 'transit_density', name: 'Transit-oriented density',
    color: 'var(--reform-transit)',
    detail: 'Allow more homes near major transit stops.' },
  { id: 'parking', name: 'Parking reform', color: 'var(--reform-parking)',
    detail: 'Let builders choose how much parking to provide.' }
];
export const format_number = (value: number) =>
  new Intl.NumberFormat('en-US', { maximumFractionDigits: 0 }).format(value);

// A schematic tile map keeps Alaska and Hawaii visible and keyboard accessible.
export const states = [
  ['01','AL','Alabama',7,6], ['02','AK','Alaska',0,7],
  ['04','AZ','Arizona',1,5], ['05','AR','Arkansas',5,5],
  ['06','CA','California',0,4], ['08','CO','Colorado',3,4],
  ['09','CT','Connecticut',10,2], ['10','DE','Delaware',10,4],
  ['11','DC','District of Columbia',10,5], ['12','FL','Florida',9,7],
  ['13','GA','Georgia',8,6], ['15','HI','Hawaii',0,8],
  ['16','ID','Idaho',1,2], ['17','IL','Illinois',6,3],
  ['18','IN','Indiana',7,3], ['19','IA','Iowa',5,3],
  ['20','KS','Kansas',4,4], ['21','KY','Kentucky',7,4],
  ['22','LA','Louisiana',5,6], ['23','ME','Maine',11,0],
  ['24','MD','Maryland',9,4], ['25','MA','Massachusetts',10,1],
  ['26','MI','Michigan',7,2], ['27','MN','Minnesota',5,1],
  ['28','MS','Mississippi',6,6], ['29','MO','Missouri',6,4],
  ['30','MT','Montana',2,1], ['31','NE','Nebraska',4,3],
  ['32','NV','Nevada',1,3], ['33','NH','New Hampshire',11,1],
  ['34','NJ','New Jersey',10,3], ['35','NM','New Mexico',2,5],
  ['36','NY','New York',9,2], ['37','NC','North Carolina',8,5],
  ['38','ND','North Dakota',3,1], ['39','OH','Ohio',8,3],
  ['40','OK','Oklahoma',4,5], ['41','OR','Oregon',0,2],
  ['42','PA','Pennsylvania',9,3], ['44','RI','Rhode Island',11,2],
  ['45','SC','South Carolina',9,5], ['46','SD','South Dakota',4,2],
  ['47','TN','Tennessee',6,5], ['48','TX','Texas',4,6],
  ['49','UT','Utah',2,3], ['50','VT','Vermont',9,1],
  ['51','VA','Virginia',8,4], ['53','WA','Washington',0,1],
  ['54','WV','West Virginia',8,2], ['55','WI','Wisconsin',6,2],
  ['56','WY','Wyoming',3,2]
].map(([fips, abbreviation, name, x, y]) => ({
  fips: String(fips), abbreviation: String(abbreviation),
  name: String(name), x: Number(x), y: Number(y)
}));
