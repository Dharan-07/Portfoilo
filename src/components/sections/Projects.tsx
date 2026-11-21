import { ArrowUpRight } from "lucide-react";
import { cn } from "@/lib/utils";
import { SectionShell } from "@/components/ui/SectionShell";
import { Reveal } from "@/components/ui/Reveal";
import { FrameImage, type FrameLike } from "@/components/ui/Frame";
import { CaseStudy } from "@/components/ui/CaseStudy";
import {
  catalogueProjects,
  featuredProject,
  type Project,
  type ProjectStatus,
} from "@/data/projects";

const statusDot: Record<ProjectStatus, string> = {
  "In development": "bg-signal",
  Built: "bg-bone/70",
  Experiment: "bg-smoke/60",
};

function Status({ status }: { status: ProjectStatus }) {
  return (
    <span className="meta inline-flex items-center gap-2 whitespace-nowrap">
      <span
        aria-hidden
        className={cn("size-1.5 shrink-0 rounded-full", statusDot[status])}
      />
      <span className="text-ash normal-case">{status}</span>
    </span>
  );
}

function RepoLink({ project }: { project: Project }) {
  if (!project.repo) return null;
  return (
    <a
      href={project.repo}
      target="_blank"
      rel="noreferrer noopener"
      className="text-micro text-ash hover:text-bone group inline-flex items-center gap-1.5 transition-colors duration-300"
    >
      Source
      <ArrowUpRight
        aria-hidden
        className="group-hover:text-signal size-3.5 transition-colors duration-300"
        strokeWidth={1.5}
      />
      <span className="sr-only">for {project.title} on GitHub</span>
    </a>
  );
}

function Stack({ items }: { items: readonly string[] }) {
  return (
    <ul className="flex flex-wrap gap-x-4 gap-y-2">
      {items.map((t) => (
        <li key={t} className="font-mono text-meta text-smoke">
          {t}
        </li>
      ))}
    </ul>
  );
}

function toFrame(project: Project): FrameLike {
  return {
    frame: project.plate,
    caption: project.title,
    aspect: "wide",
    src: project.image,
    alt: project.image ? `${project.title} interface` : undefined,
    hue: 215,
  };
}

export function Projects() {
  return (
    <SectionShell
      id="projects"
      index="03"
      label="Work"
      heading="Things I've built."
      lede="Six projects, each started to answer a question I could not answer by reading. Catalogued newest first."
    >
      {/* Featured work gets a layout of its own rather than another card. */}
      <article className="mb-24 md:mb-32">
        <Reveal>
          <FrameImage
            frame={toFrame(featuredProject)}
            sizes="(min-width: 1024px) 70vw, 100vw"
          />
        </Reveal>

        <div className="mt-10 grid gap-x-14 gap-y-9 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <Reveal className="flex flex-wrap items-center gap-x-6 gap-y-2">
              <span className="meta text-steel tabular-nums">
                {featuredProject.plate}
              </span>
              <Status status={featuredProject.status} />
              <span className="meta tabular-nums">{featuredProject.year}</span>
            </Reveal>

            <Reveal delay={0.05}>
              <h3 className="font-display text-bone mt-5 text-[clamp(1.875rem,3vw+1rem,3.25rem)] leading-[1.04] font-medium tracking-[-0.03em]">
                {featuredProject.title}
              </h3>
              <p className="text-lede text-ash mt-5 max-w-[52ch]">
                {featuredProject.summary}
              </p>
            </Reveal>

            <Reveal delay={0.1} className="mt-9">
              <CaseStudy
                paragraphs={featuredProject.caseStudy}
                projectTitle={featuredProject.title}
              />
            </Reveal>
          </div>

          <Reveal delay={0.12} className="lg:col-span-4 lg:col-start-9">
            <p className="meta mb-4">Stack</p>
            <Stack items={featuredProject.stack} />
            <div className="mt-7">
              <RepoLink project={featuredProject} />
            </div>
          </Reveal>
        </div>
      </article>

      <ol className="flex flex-col">
        {catalogueProjects.map((project) => (
          <Reveal
            key={project.id}
            as="li"
            className="hairline-t group py-10 md:py-12"
          >
            <div className="grid gap-x-10 gap-y-6 lg:grid-cols-12">
              <span className="meta text-steel group-hover:text-signal tabular-nums transition-colors duration-500 lg:col-span-1">
                {project.plate}
              </span>

              <div className="lg:col-span-5 lg:col-start-2">
                <h3 className="font-display text-title text-bone font-medium tracking-[-0.025em]">
                  {project.title}
                </h3>
                <p className="text-base text-ash mt-3.5 max-w-[50ch]">
                  {project.summary}
                </p>
                <div className="mt-7">
                  <CaseStudy
                    paragraphs={project.caseStudy}
                    projectTitle={project.title}
                  />
                </div>
              </div>

              <div className="lg:col-span-3 lg:col-start-8 lg:pt-2">
                <Stack items={project.stack} />
              </div>

              <div className="flex flex-wrap items-baseline gap-x-6 gap-y-2 lg:col-span-2 lg:col-start-11 lg:flex-col lg:items-end lg:pt-1.5">
                <Status status={project.status} />
                <span className="meta tabular-nums">{project.year}</span>
                <RepoLink project={project} />
              </div>
            </div>
          </Reveal>
        ))}
      </ol>
    </SectionShell>
  );
}
