import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { GithubStars } from '../../shared/github-stars';
import { Reveal } from '../../shared/reveal';

/** A Bambu Lab filament suggested for one part of a print. */
interface Filament {
  /** what it prints, e.g. "Frame" or "Title and ornaments" */
  part: string;
  /** the filament's name in Bambu Lab's catalogue */
  name: string;
  /** a swatch colour, close to the filament's */
  swatch: string;
  /** another filament that works as well */
  or?: string;
}

/** A download bundle (zip, built by models/pack.py) and its 3MF projects, copied to 3d/ by the site build. */
interface Pack {
  name: string;
  text: string;
  img: string;
  file: string;
  accent: string;
  /** the 3MF projects in the bundle, each its own download */
  projects: { label: string; file: string }[];
  /** suggested Bambu Lab filaments */
  filaments: Filament[];
}

/** The 2- and 3-piece 3MF projects of a board frame. */
const frameProjects = (board: string) => [
  { label: '2 pieces', file: `board-${board}-2pc.3mf` },
  { label: '3 pieces', file: `board-${board}-3pc.3mf` },
];

// Bambu Lab filaments, by their names in the Bambu Lab store. The swatches are only close to the real colours.
const MARINE_BLUE: Omit<Filament, 'part'> = { name: 'PLA Matte Marine Blue', swatch: '#1f4f8a' };
const ICE_BLUE: Omit<Filament, 'part'> = { name: 'PLA Matte Ice Blue', swatch: '#a8d8ea' };
const IVORY: Omit<Filament, 'part'> = { name: 'PLA Matte Ivory White', swatch: '#efe9d9' };
const TURQUOISE: Omit<Filament, 'part'> = { name: 'PLA Basic Turquoise', swatch: '#1fa9b0' };
const MANDARIN: Omit<Filament, 'part'> = { name: 'PLA Matte Mandarin Orange', swatch: '#ee8a55' };

const MODELS = 'https://github.com/Firestone82/secret-hitler-xl/tree/master/models';

/** The 3D-printable pieces: pictures, download bundles, print settings and assembly. */
@Component({
  selector: 'app-printing-3d',
  imports: [RouterLink, GithubStars, Reveal],
  template: `
    <div class="page narrow">
      <h1>3D printing</h1>
      <p class="lead">
        Printed pieces to play your paper copy on: a decorated frame for each board, standing President and Chancellor placards,
        an Election Tracker token, and the draw and discard piles. The paper boards and the placards' rules cards slide in, so you
        can swap in a worn or updated print in seconds.
      </p>

      <figure class="hero">
        <img src="3d/render/table.jpg" alt="A game laid out on a table: the Liberal, Fascist and Communist boards in their frames with policies on them, the placards standing behind them, the policy deck and discard pile at the sides, and the players' cards and ballots in front" />
        <figcaption>A game in progress: all three boards in their frames, the placards, the piles and the players' cards.</figcaption>
      </figure>

      <h2 class="sec">Downloads</h2>
      <p>
        Download a coloured 3MF project on its own, or the ZIP with the ready-to-slice STL files and the 3MF projects. Each 3MF opens in PrusaSlicer, Bambu Studio and Orca Slicer with
        the titles and ornaments already painted for a second filament. Each frame comes as a <b>2-piece</b> set for beds of
        210 mm and more, and a <b>3-piece</b> set for 180 mm beds (Prusa Mini, Bambu A1 mini).
      </p>
      <div class="packs">
        @for (p of packs; track p.file) {
          <div class="pack" appReveal [style.--accent]="p.accent">
            <img [src]="p.img" alt="" loading="lazy" />
            <div class="txt">
              <h3>{{ p.name }}</h3>
              <div class="about">
                <p>{{ p.text }}</p>
                <aside class="fil" [attr.aria-label]="'Suggested Bambu Lab filaments for ' + p.name">
                  <h4>Bambu Lab filaments</h4>
                  <ul>
                    @for (f of p.filaments; track f.part) {
                      <li>
                        <span class="sw" [style.background]="f.swatch" aria-hidden="true"></span>
                        <span><small>{{ f.part }}</small>{{ f.name }}@if (f.or) {<em> or {{ f.or }}</em>}</span>
                      </li>
                    }
                  </ul>
                </aside>
              </div>
              <div class="dl">
                @for (f of p.projects; track f.file) {
                  <a class="btn ghost" [href]="'3d/3mf/' + f.file" download><b>3MF</b> {{ f.label }}</a>
                }
                <a class="btn primary" [href]="'3d/' + p.file" download><b>ZIP</b> STL + 3MF</a>
              </div>
            </div>
          </div>
        }
      </div>
      <a class="all" href="3d/secret-hitler-xl-3d-all.zip" download>Download everything in one ZIP</a>

      <h2 class="sec">What you need</h2>
      <div class="cols">
        <section class="box" appReveal>
          <h3>Printing</h3>
          <ul>
            <li><b>PLA or PETG</b>, 0.2 mm layers, 15 % infill, 3 perimeters.</li>
            <li><b>No supports.</b> Every part is laid out the way it prints: frames and pile trays floor down, placards and printed piles face down.</li>
            <li><b>Two colours</b> with the 3MF files, or a filament change at 6.6 mm on the frames and after the first 0.6 mm on the placards and printed piles.</li>
            <li>About 170 g of filament for a board frame, 30 g for a placard, 10 g for a printed pile and 20 g for a tray.</li>
            <li>The filaments on each download are suggestions from the Bambu Lab range. Any PLA in a close colour works.</li>
          </ul>
        </section>
        <section class="box" appReveal>
          <h3>Parts and paper</h3>
          <ul>
            <li><b>4 × 2 mm disc magnets</b>: 4 for a 2-piece frame, 8 for a 3-piece frame, and a little super glue.</li>
            <li>The <b>borderless</b> boards from the <a routerLink="/print">print builder</a>, cut on the crop marks. Thin card (200 to 300 g/m²) slides in best.</li>
            <li>The rules half of each paper placard, cut off along the dotted line.</li>
            <li>For the slide-in pile trays, the paper draw and discard pile cards, cut on the crop marks. The deck pocket takes sleeved tiles.</li>
          </ul>
        </section>
      </div>

      <h2 class="sec">Putting it together</h2>
      <div class="steps">
        <figure appReveal>
          <img src="3d/render/frame-joints.jpg" alt="Three frame pieces upside down, with the tongues and their holes" loading="lazy" />
          <figcaption>Each piece has two tongues on the bottom of its right-hand end, and the next piece has the holes for them.
            Glue the magnets into the round pockets in the joint faces, so that every magnet attracts the one across the joint.
            Then lower each piece onto the tongues of the one before it, and the magnets pull the joint closed.</figcaption>
        </figure>
        <figure appReveal>
          <img src="3d/render/frame-liberal.jpg" alt="The Liberal frame with the Election Tracker token" loading="lazy" />
          <figcaption>Slide the board in from the right-hand end. The Liberal frame has a notch in front of the Election Tracker,
            so the token stays in full view.</figcaption>
        </figure>
        <figure appReveal>
          <img src="3d/render/placard-back.jpg" alt="The backs of the placards, with the rules cards and the stand triangles" loading="lazy" />
          <figcaption>The rules card slides into the pocket on the back of its placard from the top, and the triangles at the ends
            hold the placard up.</figcaption>
        </figure>
        <figure appReveal>
          <img src="3d/render/pile-slide-in.jpg" alt="The draw and discard pile trays with the paper pile cards in them, and a deck of sleeved policy tiles in the draw pile's pocket" loading="lazy" />
          <figcaption>The paper pile card slides into its tray from the top edge, and the policy deck lies on it in the pocket, which fits
            sleeved tiles (mini euro sleeves). To swap the card, push it out of the top with a finger in the pocket. The printed piles need nothing: the deck lies on the plate.</figcaption>
        </figure>
      </div>

      <h2 class="sec">Coming soon</h2>
      <div class="plan">
        @for (p of planned; track p.name) {
          <div class="item" appReveal>
            <div class="ico" aria-hidden="true"><svg viewBox="0 0 24 24"><path [attr.d]="p.icon" /></svg></div>
            <div><div class="row"><h3>{{ p.name }}</h3><span class="chip soon">Coming soon</span></div><p>{{ p.text }}</p></div>
          </div>
        }
      </div>

      <section class="box last" appReveal>
        <h2>Change the models</h2>
        <p>The pieces are made in OpenSCAD, and every size is a parameter: the fit of the paper, the slot height, the magnets and more.
          The sources and the full print guide are in the <a [href]="models" target="_blank" rel="noopener">models folder on GitHub</a>.
          Printed a set? Share a photo or an idea in an issue.</p>
        <app-github-stars size="big" />
      </section>
    </div>
  `,
  styles: `
    h1 { font-size: 2.4rem; margin: .5rem 0 .2rem; }
    .lead { font-size: 1.05rem; }
    .hero { display: block; margin: 1rem 0 .5rem; background: #fff; border-radius: 14px; overflow: hidden; }
    .hero img { display: block; width: 100%; }
    .hero figcaption { padding: .6rem 1rem; color: var(--muted); font-size: .93rem; }
    .sec { font-size: 1.8rem; margin: 2rem 0 .4rem; }
    .packs { display: grid; grid-template-columns: repeat(2, 1fr); gap: 1rem; margin: 1rem 0 .6rem; }
    .pack { display: flex; flex-direction: column; background: #fff; border-radius: 14px; overflow: hidden; border-top: 5px solid var(--accent); }
    .pack img { width: 100%; aspect-ratio: 16 / 7; object-fit: contain; background: #d3cbbd; }
    .pack .txt { padding: .8rem 1rem 1rem; display: flex; flex-direction: column; flex: 1; }
    .pack h3 { margin: 0 0 .2rem; font-size: 1.35rem; }
    .about { display: grid; grid-template-columns: 1fr 1fr; gap: .9rem; flex: 1; margin-bottom: .8rem; }
    .pack p { margin: 0; color: var(--muted); font-size: .93rem; }
    .fil { border-left: 2px solid var(--line); padding-left: .8rem; }
    .fil h4 { margin: 0 0 .3rem; font-size: .75rem; letter-spacing: .06em; text-transform: uppercase; color: var(--muted); }
    .fil ul { list-style: none; margin: 0; padding: 0; }
    .fil li { display: flex; gap: .5rem; align-items: flex-start; margin: .3rem 0; font-size: .85rem; line-height: 1.25; }
    .fil small { display: block; font-size: .72rem; color: var(--muted); }
    .fil em { font-style: normal; color: var(--muted); }
    .sw { flex: none; width: 14px; height: 14px; margin-top: .15rem; border-radius: 50%; box-shadow: inset 0 0 0 1px rgba(0, 0, 0, .25); }
    .dl { display: flex; flex-wrap: wrap; gap: .5rem; }
    .dl .btn { text-decoration: none; font-size: .9rem; }
    .dl .btn b { font-weight: 800; margin-right: .2rem; }
    .all { font-weight: 600; }
    .cols { display: grid; grid-template-columns: repeat(2, 1fr); gap: 1rem; margin-top: .8rem; }
    .box { background: #fff; border-radius: 14px; padding: 1.1rem 1.3rem 1.2rem; }
    .box h3 { margin: 0 0 .3rem; font-size: 1.35rem; }
    .box ul { margin: 0; padding-left: 1.2rem; }
    .box li { margin: .35rem 0; }
    .steps { display: grid; gap: 1rem; margin-top: .8rem; }
    .steps figure { margin: 0; display: grid; grid-template-columns: 1.3fr 1fr; gap: 1rem; align-items: center; background: #fff; border-radius: 14px; overflow: hidden; }
    .steps figure img { width: 100%; height: 100%; object-fit: cover; background: #d3cbbd; }
    .steps figcaption { padding: 1rem 1.2rem 1rem 0; }
    .plan { display: grid; grid-template-columns: 1fr; gap: 1rem; margin: .8rem 0 1.5rem; }
    .item { display: flex; gap: .9rem; background: #fff; border-radius: 14px; padding: 1rem 1.1rem; border: 2px dashed var(--line); }
    .item > div:last-child { flex: 1; }
    .row { display: flex; align-items: center; justify-content: space-between; gap: 1rem; }
    .soon { flex: none; background: var(--orange); color: #2a1206; }
    .ico { flex: none; width: 44px; height: 44px; border-radius: 10px; background: #ece6d3; display: grid; place-items: center; }
    .ico svg { width: 24px; height: 24px; fill: none; stroke: var(--dark); stroke-width: 1.7; stroke-linecap: round; stroke-linejoin: round; }
    .item h3 { margin: 0 0 .15rem; font-size: 1.3rem; }
    .item p { margin: 0; color: var(--muted); font-size: .93rem; }
    .last h2 { margin: 0 0 .3rem; font-size: 1.6rem; }
    .last p { margin: .3rem 0 1rem; }
    @media (max-width: 640px) {
      .packs, .cols, .about { grid-template-columns: 1fr; }
      .fil { border-left: 0; padding-left: 0; border-top: 2px solid var(--line); padding-top: .6rem; }
      .steps figure { grid-template-columns: 1fr; }
      .steps figcaption { padding: 0 1rem 1rem; }
    }
  `,
})
export class Printing3dPage {
  readonly models = MODELS;

  readonly packs: Pack[] = [
    { name: 'Liberal board frame', text: 'Laurels and columns, in 2 or 3 pieces, with a notch so the Election Tracker stays in view.',
      img: '3d/render/frame-liberal.jpg', file: 'secret-hitler-xl-3d-liberal-frame.zip', accent: 'var(--lib)', projects: frameProjects('liberal'),
      filaments: [{ part: 'Frame', ...MARINE_BLUE }, { part: 'Title and ornaments', ...ICE_BLUE }] },
    { name: 'Fascist board frame', text: 'Chains and daggers, in 2 or 3 pieces. One frame takes the 5-6, 7-8 and 9+ boards.',
      img: '3d/render/frame-fascist.jpg', file: 'secret-hitler-xl-3d-fascist-frame.zip', accent: 'var(--fas)', projects: frameProjects('fascist'),
      filaments: [{ part: 'Frame', name: 'PLA Matte Scarlet Red', swatch: '#b3261e', or: 'PLA Basic Orange' }, { part: 'Title and ornaments', ...IVORY }] },
    { name: 'Communist board frame', text: 'Chains and wheat, in 2 or 3 pieces.',
      img: '3d/render/frame-communist.jpg', file: 'secret-hitler-xl-3d-communist-frame.zip', accent: 'var(--com)', projects: frameProjects('communist'),
      filaments: [{ part: 'Frame', name: 'PLA Matte Dark Red', swatch: '#7a1d17' }, { part: 'Title and ornaments', ...IVORY }] },
    { name: 'Placards and token', text: 'President and Chancellor placards with the title in a second colour and a pocket for the rules card, and the Election Tracker token.',
      img: '3d/render/placard-front.jpg', file: 'secret-hitler-xl-3d-placards-and-token.zip', accent: 'var(--orange)',
      projects: [{ label: 'placards and token', file: 'placards-and-token.3mf' }],
      filaments: [
        { part: 'Placards', name: 'PLA Matte Charcoal', swatch: '#3a3a3a', or: 'PLA Matte Dark Brown' },
        { part: 'Placard titles', ...IVORY },
        { part: 'Token', name: 'PLA Basic Gold', swatch: '#c9a344' },
      ] },
    { name: 'Draw and discard piles, printed', text: 'The DRAW 3 and DISCARD 2 cards in plastic, with the dotted ring, the policy sheet and the label inlaid in a second colour. The policy deck lies on top.',
      img: '3d/render/pile-printed.jpg', file: 'secret-hitler-xl-3d-piles-printed.zip', accent: 'var(--lib)',
      projects: [{ label: 'both piles', file: 'piles-printed.3mf' }],
      filaments: [{ part: 'Draw pile', ...TURQUOISE }, { part: 'Discard pile', ...MANDARIN }, { part: 'Art and label', ...IVORY }] },
    { name: 'Draw and discard piles, slide-in', text: 'Trays for the paper pile cards: the card slides in from the top, and the policy deck lies on it in a pocket sized for sleeved tiles, with the label in view below.',
      img: '3d/render/pile-slide-in.jpg', file: 'secret-hitler-xl-3d-piles-slide-in.zip', accent: 'var(--orange)',
      projects: [{ label: 'both trays', file: 'piles-slide-in.3mf' }],
      filaments: [{ part: 'Draw tray', ...TURQUOISE }, { part: 'Discard tray', ...MANDARIN }] },
  ];

  /** what is still on the way */
  readonly planned = [
    { name: 'Box to fit all components', text: 'A printable box that holds the frames, placards, cards and tokens for the whole game.',
      icon: 'M3 7l9-4 9 4v10l-9 4-9-4zM3 7l9 4 9-4M12 11v10' },
  ];
}
