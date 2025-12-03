import { Routes, Route, Navigate } from 'react-router-dom'
import AppLayout from '../layouts/AppLayout'
import Login from '../pages/auth/Login'
import AdminDashboard from '../pages/admin/Dashboard'
import TeacherDashboard from '../pages/teacher/Dashboard'
import StudentDashboard from '../pages/student/Dashboard'
import { useAuth } from '../context/AuthContext'

export default function AppRoutes() {
    const { loading } = useAuth()

    if (loading) {
        return <div>Loading...</div>
    }

    return (
        <Routes>
            <Route path="/login" element={<Login />} />

            <Route element={<AppLayout />}>
                <Route path="/" element={<Navigate to="/login" replace />} />

                {/* Protected Routes Placeholders */}
                <Route path="/admin" element={<AdminDashboard />} />
                <Route path="/teacher" element={<TeacherDashboard />} />
                <Route path="/student" element={<StudentDashboard />} />
            </Route>
        </Routes>
    )
}
