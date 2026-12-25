import { useState } from "react";
import { NavLink, useLocation } from "react-router-dom";

const MAIN = [
  { to:"/",         icon:"⚡", label:"Today"    },
  { to:"/calendar", icon:"🗓️", label:"Week"     },
  { to:"/goals",    icon:"🎯", label:"Goals"    },
  { to:"/projects", icon:"📦", label:"Projects" },
  { to:"/exams",    icon:"📚", label:"Exams"    },
];
const MORE = [
  { to:"/habits",   icon:"🏆", label:"Habits"        },
  { to:"/content",  icon:"📱", label:"Content"       },
  { to:"/weekly",   icon:"🌙", label:"Weekly review" },
  { to:"/settings", icon:"⚙️", label:"Settings"      },
];

function Tab({ icon, label, active }) {
  return (
    <>
      <span className="text-base leading-none">{icon}</span>
      <span className="text-xs" style={{color:active?"#7f77dd":"#777",fontWeight:active?500:400}}>{label}</span>
    </>
  );
}

const tabClass = (active) =>
  `flex-1 flex flex-col items-center py-2.5 gap-0.5 transition-all ${active?"opacity-100":"opacity-50"}`;

export default function Nav() {
  const [open, setOpen] = useState(false);
  const { pathname } = useLocation();
  const inMore = MORE.some(n => n.to === pathname);

  return (
    <>
      {open && <div className="fixed inset-0 z-40" onClick={() => setOpen(false)} />}
      <nav className="fixed bottom-0 left-0 right-0 z-50"
        style={{background:"#0a0a0a", borderTop:"0.5px solid #1e1e1e"}}>
        {open && (
          <div className="max-w-lg mx-auto grid grid-cols-2 gap-2 p-3" style={{borderBottom:"0.5px solid #1e1e1e"}}>
            {MORE.map(n => (
              <NavLink key={n.to} to={n.to} onClick={() => setOpen(false)}
                className="card flex items-center gap-2 p-3 text-sm text-gray-300">
                <span>{n.icon}</span>{n.label}
              </NavLink>
            ))}
          </div>
        )}
        <div className="flex max-w-lg mx-auto">
          {MAIN.map(n => (
            <NavLink key={n.to} to={n.to} end={n.to==="/"} onClick={() => setOpen(false)}
              className={({isActive}) => tabClass(isActive)}>
              {({isActive}) => <Tab {...n} active={isActive} />}
            </NavLink>
          ))}
          <button onClick={() => setOpen(o => !o)} aria-expanded={open} className={tabClass(open || inMore)}>
            <Tab icon="☰" label="More" active={open || inMore} />
          </button>
        </div>
        <div style={{height:"env(safe-area-inset-bottom,0px)"}} />
      </nav>
    </>
  );
}
