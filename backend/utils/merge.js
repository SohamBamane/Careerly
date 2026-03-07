// utils/merge.js
const normalize = (s = '') => s.toLowerCase().replace(/[^a-z0-9+ ]/g, '').trim();
const sim = (a, b) => {
    const A = new Set(normalize(a).split(/\s+/));
    const B = new Set(normalize(b).split(/\s+/));
    const inter = [...A].filter(x => B.has(x)).length;
    const union = new Set([...A, ...B]).size;
    return union ? inter / union : 0;
};

function mergeRoadmaps(roadmaps, careerGoalFallback) {
    // Flatten all stages/skills
    const buckets = []; // merged skill buckets

    for (const r of roadmaps) {
        for (const st of (r.stages || [])) {
            const skills = Array.isArray(st.skills) ? st.skills : [];
            for (const sk of skills) {
                let placed = false;
                for (const b of buckets) {
                    if (sim(b.name, sk.name) >= 0.6) {
                        b.votes += 1;
                        b.hoursTotal += Number(sk.estimated_hours || 8);
                        if (sk.description) b.descriptions.add(sk.description);
                        if (sk.project) b.projects.add(sk.project);
                        placed = true;
                        break;
                    }
                }
                if (!placed) {
                    const desc = new Set(); if (sk.description) desc.add(sk.description);
                    const proj = new Set(); if (sk.project) proj.add(sk.project);
                    buckets.push({
                        name: sk.name,
                        votes: 1,
                        hoursTotal: Number(sk.estimated_hours || 8),
                        descriptions: desc,
                        projects: proj
                    });
                }
            }
        }
    }

    // Rank by votes (how many models suggested the skill), then hours
    buckets.sort((a, b) => b.votes - a.votes || b.hoursTotal - a.hoursTotal);

    // Simple 3-stage split
    const stageCount = 3;
    const perStage = Math.ceil(buckets.length / stageCount);
    const stages = [];
    for (let i = 0; i < stageCount; i++) {
        const chunk = buckets.slice(i * perStage, (i + 1) * perStage);
        stages.push({
            title: `Stage ${i + 1}`,
            estimated_weeks: Math.max(4, Math.round(chunk.length * 2)),
            skills: chunk.map(b => ({
                name: b.name,
                description: [...b.descriptions][0] || 'Learn fundamentals + practice.',
                estimated_hours: Math.max(6, Math.round(b.hoursTotal / b.votes)),
                project: [...b.projects][0] || 'Mini-project to apply the skill.'
            }))
        });
    }

    return {
        careerGoal: roadmaps[0]?.careerGoal || careerGoalFallback || 'Your Goal',
        stages
    };
}

module.exports = { mergeRoadmaps };
