import { BrowserRouter, Routes, Route } from "react-router-dom";
import { useAppState } from "./hooks/useStorage";
import Nav from "./components/Nav";
import Today from "./pages/Today";
import Calendar from "./pages/Calendar";
import Goals from "./pages/Goals";
import Habits from "./pages/Habits";
import Projects from "./pages/Projects";
import Content from "./pages/Content";
import Exams from "./pages/Exams";
import Weekly from "./pages/Weekly";
import Settings from "./pages/Settings";

export default function App() {
  const appState = useAppState();

  return (
    <BrowserRouter>
      <div
        className="max-w-lg mx-auto px-3 pt-4"
        style={{ paddingBottom: "90px" }}
      >
        <Routes>
          <Route path="/" element={<Today appState={appState} />} />
          <Route path="/calendar" element={<Calendar appState={appState} />} />
          <Route path="/goals" element={<Goals appState={appState} />} />
          <Route path="/habits" element={<Habits appState={appState} />} />
          <Route path="/projects" element={<Projects appState={appState} />} />
          <Route path="/exams" element={<Exams appState={appState} />} />
          <Route path="/content" element={<Content appState={appState} />} />
          <Route path="/weekly" element={<Weekly appState={appState} />} />
          <Route path="/settings" element={<Settings appState={appState} />} />
        </Routes>
      </div>
      <Nav />
    </BrowserRouter>
  );
}