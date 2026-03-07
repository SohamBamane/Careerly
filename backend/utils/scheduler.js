// Simple greedy scheduler which maps skills with estimated_hours into weekly buckets

/**
 * skills: [ { name, estimated_hours } ]
 * weeklyHours: number
 *
 * Returns: [ { week: number, items: [ { skill, hours } ] } ]
 */
function scheduleSkillsIntoWeeks(skills = [], weeklyHours = 10) {
  const weeks = [];
  let currentWeek = 1;
  let remaining = weeklyHours;

  for (const skill of skills) {
    const hours = skill.estimated_hours || 10; // fallback
    let left = hours;

    while (left > 0) {
      if (!weeks[currentWeek]) weeks[currentWeek] = { week: currentWeek, items: [] };

      const take = Math.min(remaining, left);
      weeks[currentWeek].items.push({ skill: skill.name, hours: take });
      remaining -= take;
      left -= take;

      if (remaining === 0) {
        currentWeek++;
        remaining = weeklyHours;
      }
    }
  }

  // Filter undefined slots and return array
  return weeks.filter(Boolean);
}

module.exports = { scheduleSkillsIntoWeeks };