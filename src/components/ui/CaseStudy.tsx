"use client";

import { useId, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { Minus, Plus } from "lucide-react";

type CaseStudyProps = {
  paragraphs: string[];
  /** Named so the control reads clearly when several are on the page. */
  projectTitle: string;
};

export function CaseStudy({ paragraphs, projectTitle }: CaseStudyProps) {
  const [open, setOpen] = useState(false);
  const reduced = useReducedMotion();
  const panelId = useId();

  const body = (
    <div className="max-w-[62ch] space-y-5 pt-7">
      {paragraphs.map((p, i) => (
        <p key={i} className="text-micro text-ash leading-[1.75]">
          {p}
        </p>
      ))}
    </div>
  );

  return (
    <div>
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-expanded={open}
        aria-controls={panelId}
        className="text-ash hover:text-bone group inline-flex items-center gap-2.5 transition-colors duration-300"
      >
        {open ? (
          <Minus aria-hidden className="size-3.5" strokeWidth={1.5} />
        ) : (
          <Plus aria-hidden className="size-3.5" strokeWidth={1.5} />
        )}
        <span className="meta group-hover:text-bone transition-colors duration-300">
          {open ? "Close" : "Case study"}
          <span className="sr-only"> for {projectTitle}</span>
        </span>
      </button>

      {reduced ? (
        open ? (
          <div id={panelId}>{body}</div>
        ) : null
      ) : (
        <AnimatePresence initial={false}>
          {open ? (
            <motion.div
              id={panelId}
              key="panel"
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: "auto", opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              transition={{ duration: 0.5, ease: [0.16, 1, 0.3, 1] }}
              className="overflow-hidden"
            >
              {body}
            </motion.div>
          ) : null}
        </AnimatePresence>
      )}
    </div>
  );
}
