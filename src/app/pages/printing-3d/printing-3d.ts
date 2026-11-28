import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { GithubStars } from '../../shared/github-stars';
import { Reveal } from '../../shared/reveal';

/** A download bundle (zip, built by models/pack.py) and its 3MF projects, copied to 3d/ by the site build. */
interface Pack {
  name: string;
  text: string;
  img: string;
  file: string;
  accent: string;
  /** the 3MF projects in the bundle, each its own download */
  projects: { label: string; file: string }[];
}

/** The 2- and 3-piece 3MF projects of a board frame. */
const frameProjects = (board: string) => [
  { label: '2 pieces', file: `board-${board}-2pc.3mf` },
  { label: '3 pieces', file: `board-${board}-3pc.3mf` },
];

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
        and an Election Tracker token. The paper boards and the placards' rules cards slide in, so you can swap in a worn or
        updated print in seconds.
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
              <p>{{ p.text }}</p>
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
            <li><b>No supports.</b> Every part is laid out the way it prints: frames floor down, placards face down.</li>
            <li><b>Two colours</b> with the 3MF files, or a filament change at 6.6 mm on the frames and after the first 0.6 mm on the placards.</li>
            <li>About 170 g of filament for a board frame and 30 g for a placard.</li>
          </ul>
        </section>
        <section class="box" appReveal>
          <h3>Parts and paper</h3>
          <ul>
            <li><b>4 × 2 mm disc magnets</b>: 4 for a 2-piece frame, 8 for a 3-piece frame, and a little super glue.</li>
            <li>The <b>borderless</b> boards from the <a routerLink="/print">print builder</a>, cut on the crop marks. Thin card (200 to 300 g/m²) slides in best.</li>
            <li>The rules half of each paper placard, cut off along the dotted line.</li>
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
    .pack p { margin: 0 0 .8rem; color: var(--muted); font-size: .93rem; flex: 1; }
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
      .packs, .cols { grid-template-columns: 1fr; }
      .steps figure { grid-template-columns: 1fr; }
      .steps figcaption { padding: 0 1rem 1rem; }
    }
  `,
})
export class Printing3dPage {
  readonly models = MODELS;

  readonly packs: Pack[] = [
    { name: 'Liberal board frame', text: 'Laurels and columns, in 2 or 3 pieces, with a notch so the Election Tracker stays in view.',
      img: '3d/render/frame-liberal.jpg', file: 'secret-hitler-xl-3d-liberal-frame.zip', accent: 'var(--lib)', projects: frameProjects('liberal') },
    { name: 'Fascist board frame', text: 'Chains and daggers, in 2 or 3 pieces. One frame takes the 5-6, 7-8 and 9+ boards.',
      img: '3d/render/frame-fascist.jpg', file: 'secret-hitler-xl-3d-fascist-frame.zip', accent: 'var(--fas)', projects: frameProjects('fascist') },
    { name: 'Communist board frame', text: 'Chains and wheat, in 2 or 3 pieces.',
      img: '3d/render/frame-communist.jpg', file: 'secret-hitler-xl-3d-communist-frame.zip', accent: 'var(--com)', projects: frameProjects('communist') },
    { name: 'Placards and token', text: 'President and Chancellor placards with the title in a second colour and a pocket for the rules card, and the Election Tracker token.',
      img: '3d/render/placard-front.jpg', file: 'secret-hitler-xl-3d-placards-and-token.zip', accent: 'var(--orange)',
      projects: [{ label: 'placards and token', file: 'placards-and-token.3mf' }] },
  ];

  /** what is still on the way */
  readonly planned = [
    { name: 'Box to fit all components', text: 'A printable box that holds the frames, placards, cards and tokens for the whole game.',
      icon: 'M3 7l9-4 9 4v10l-9 4-9-4zM3 7l9 4 9-4M12 11v10' },
  ];
}
