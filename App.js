import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import AdminDashboard from "./components/admin/AdminDashboard";
import Login from "./components/Login";
import TeacherDashboard from "./components/TeacherDashboard";
import SuperintendentDashboard from "./components/SuperintendentDashboard";
import "./App.css";

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<Login />} />
        <Route path="/admin" element={<AdminDashboard />} />
        <Route path="/teacher/:subject" element={<TeacherDashboard />} />
        <Route path="/superintendent" element={<SuperintendentDashboard />} />
      </Routes>
    </Router>
  );
}

export default App;