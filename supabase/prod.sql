------------------------------------------------------
-- SCHOOL MANAGEMENT SYSTEM – MASTER SCHEMA FILE
-- This is the ONLY schema file for the entire project.
-- All tables, functions, RLS and seeds will be placed here.
-- This file must be IDEMPOTENT. Use IF NOT EXISTS everywhere.
------------------------------------------------------

-- ====================================================
-- 1. EXTENSIONS
-- ====================================================

-- (placeholder: enable uuid-ossp, pgcrypto, etc.)

-- ====================================================
-- 2. ENUM TYPES
-- ====================================================

-- (placeholder: role enums, staff enums, status enums)

-- ====================================================
-- 3. TABLES
-- ====================================================

-- 3.1 Core user tables
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID,
    name TEXT NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS role_permissions (
    role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
    permission_id UUID REFERENCES permissions(id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE IF NOT EXISTS user_roles (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
    school_id UUID,
    PRIMARY KEY (user_id, role_id, school_id)
);

-- 3.2 School metadata
CREATE TABLE IF NOT EXISTS schools_meta (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    address TEXT,
    phone TEXT,
    email TEXT,
    website TEXT,
    logo_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.3 Academic tables
CREATE TABLE IF NOT EXISTS classes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    section TEXT,
    grade_level INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    class_id UUID REFERENCES classes(id) ON DELETE SET NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    admission_number TEXT,
    dob DATE,
    gender TEXT,
    address TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS parents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT,
    email TEXT,
    address TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_parents (
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES parents(id) ON DELETE CASCADE,
    relationship TEXT,
    PRIMARY KEY (student_id, parent_id)
);

CREATE TABLE IF NOT EXISTS teachers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    specialization TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    code TEXT,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.4 Attendance & timetable
CREATE TABLE IF NOT EXISTS attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    status TEXT NOT NULL,
    remarks TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS timetables (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    day_of_week TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS timetable_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    timetable_id UUID REFERENCES timetables(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    teacher_id UUID REFERENCES teachers(id) ON DELETE SET NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room_number TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.5 Assignments & submissions
CREATE TABLE IF NOT EXISTS assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    teacher_id UUID REFERENCES teachers(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    description TEXT,
    due_date TIMESTAMP WITH TIME ZONE,
    file_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID REFERENCES assignments(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    submission_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    file_url TEXT,
    grade TEXT,
    feedback TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.6 Exams & results
CREATE TABLE IF NOT EXISTS exams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    start_date DATE,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS exam_schedules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_id UUID REFERENCES exams(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    exam_date DATE NOT NULL,
    start_time TIME,
    end_time TIME,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS results (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_id UUID REFERENCES exams(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    marks_obtained NUMERIC,
    total_marks NUMERIC,
    grade TEXT,
    remarks TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.7 Fees & finance
CREATE TABLE IF NOT EXISTS fee_structures (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    amount NUMERIC NOT NULL,
    due_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS invoices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    fee_structure_id UUID REFERENCES fee_structures(id) ON DELETE SET NULL,
    amount_due NUMERIC NOT NULL,
    amount_paid NUMERIC DEFAULT 0,
    status TEXT DEFAULT 'Unpaid',
    due_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    invoice_id UUID REFERENCES invoices(id) ON DELETE CASCADE,
    amount NUMERIC NOT NULL,
    payment_method TEXT,
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    reference_number TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.8 Support staff & operations
CREATE TABLE IF NOT EXISTS staff (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    position TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS staff_roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    role TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS shift_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    shift_name TEXT,
    start_time TIME,
    end_time TIME,
    days_of_week TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS staff_attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    status TEXT NOT NULL,
    check_in_time TIME,
    check_out_time TIME,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    assigned_to UUID REFERENCES staff(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    description TEXT,
    due_date TIMESTAMP WITH TIME ZONE,
    status TEXT DEFAULT 'Pending',
    priority TEXT DEFAULT 'Medium',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS incident_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    reporter_id UUID REFERENCES users(id) ON DELETE SET NULL,
    student_id UUID REFERENCES students(id) ON DELETE SET NULL,
    description TEXT NOT NULL,
    severity TEXT,
    status TEXT DEFAULT 'Open',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.9 Transport
CREATE TABLE IF NOT EXISTS vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    vehicle_number TEXT NOT NULL,
    capacity INTEGER,
    type TEXT,
    status TEXT DEFAULT 'Active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bus_routes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    route_name TEXT NOT NULL,
    start_point TEXT,
    end_point TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bus_stops (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    route_id UUID REFERENCES bus_routes(id) ON DELETE CASCADE,
    stop_name TEXT NOT NULL,
    stop_order INTEGER,
    arrival_time TIME,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bus_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    route_id UUID REFERENCES bus_routes(id) ON DELETE CASCADE,
    vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
    driver_id UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bus_stop_students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stop_id UUID REFERENCES bus_stops(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    pickup_time TIME,
    drop_time TIME,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bus_route_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    route_id UUID REFERENCES bus_routes(id) ON DELETE CASCADE,
    driver_id UUID REFERENCES staff(id) ON DELETE SET NULL,
    date DATE NOT NULL,
    start_time TIME,
    end_time TIME,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.10 Hostel (optional module)
CREATE TABLE IF NOT EXISTS hostel_rooms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    room_number TEXT NOT NULL,
    capacity INTEGER,
    type TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS hostel_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id UUID REFERENCES hostel_rooms(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    start_date DATE,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS hostel_attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    status TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.11 Documents / storage references
CREATE TABLE IF NOT EXISTS documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools_meta(id) ON DELETE CASCADE,
    uploader_id UUID REFERENCES users(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    file_url TEXT NOT NULL,
    file_type TEXT,
    related_to TEXT,
    related_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ====================================================
-- 4. STORAGE BUCKETS
-- ====================================================

-- Create Buckets (Idempotent)
INSERT INTO storage.buckets (id, name, public) VALUES
('branding', 'branding', false),
('student_documents', 'student_documents', false),
('teacher_documents', 'teacher_documents', false),
('notes', 'notes', false),
('assignments', 'assignments', false),
('submissions', 'submissions', false),
('announcements', 'announcements', false),
('fees_receipts', 'fees_receipts', false),
('transport_files', 'transport_files', false),
('staff_documents', 'staff_documents', false),
('hostel_documents', 'hostel_documents', false),
('general_documents', 'general_documents', false)
ON CONFLICT (id) DO NOTHING;

-- STORAGE POLICIES
-- Note: storage.objects RLS is enabled by default in Supabase.

-- ADMIN GLOBAL POLICY
CREATE POLICY "Admin Full Access Storage" ON storage.objects
FOR ALL USING (
    bucket_id IN ('branding', 'student_documents', 'teacher_documents', 'notes', 'assignments', 'submissions', 'announcements', 'fees_receipts', 'transport_files', 'staff_documents', 'hostel_documents', 'general_documents')
    AND (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    )
);

-- 1. BRANDING
CREATE POLICY "Auth Read Branding" ON storage.objects
FOR SELECT USING (bucket_id = 'branding' AND auth.role() = 'authenticated');

-- 2. STUDENT DOCUMENTS (Path: student_id/*)
CREATE POLICY "Student Read Own Docs" ON storage.objects
FOR SELECT USING (
    bucket_id = 'student_documents' 
    AND EXISTS (SELECT 1 FROM students WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
);

CREATE POLICY "Parent Read Child Docs" ON storage.objects
FOR SELECT USING (
    bucket_id = 'student_documents' 
    AND can_view_student(auth.uid(), (storage.foldername(name))[1]::uuid)
);

-- 3. TEACHER DOCUMENTS (Path: teacher_id/*)
CREATE POLICY "Teacher Manage Own Docs" ON storage.objects
FOR ALL USING (
    bucket_id = 'teacher_documents'
    AND EXISTS (SELECT 1 FROM teachers WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
);

-- 4. NOTES & ASSIGNMENTS (Path: class_id/*)
CREATE POLICY "View Class Assignments" ON storage.objects
FOR SELECT USING (
    bucket_id IN ('assignments', 'notes')
    AND (
        EXISTS (SELECT 1 FROM students WHERE class_id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
        OR
        EXISTS (
            SELECT 1 FROM students s
            JOIN student_parents sp ON s.id = sp.student_id
            JOIN parents p ON sp.parent_id = p.id
            WHERE s.class_id::text = (storage.foldername(name))[1] AND p.user_id = auth.uid()
        )
        OR
        is_class_teacher(auth.uid(), (storage.foldername(name))[1]::uuid)
    )
);

CREATE POLICY "Teacher Upload Assignments" ON storage.objects
FOR INSERT WITH CHECK (
    bucket_id IN ('assignments', 'notes')
    AND is_class_teacher(auth.uid(), (storage.foldername(name))[1]::uuid)
);

CREATE POLICY "Teacher Delete Assignments" ON storage.objects
FOR DELETE USING (
    bucket_id IN ('assignments', 'notes')
    AND is_class_teacher(auth.uid(), (storage.foldername(name))[1]::uuid)
);

-- 5. SUBMISSIONS (Path: student_id/*)
CREATE POLICY "Student Upload Submission" ON storage.objects
FOR INSERT WITH CHECK (
    bucket_id = 'submissions'
    AND EXISTS (SELECT 1 FROM students WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
);

CREATE POLICY "Student Read Own Submission" ON storage.objects
FOR SELECT USING (
    bucket_id = 'submissions'
    AND EXISTS (SELECT 1 FROM students WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
);

CREATE POLICY "Teacher Read Submissions" ON storage.objects
FOR SELECT USING (
    bucket_id = 'submissions'
    AND EXISTS (
        SELECT 1 FROM students s
        WHERE s.id::text = (storage.foldername(name))[1]
        AND is_class_teacher(auth.uid(), s.class_id)
    )
);

-- 6. STAFF DOCUMENTS (Path: staff_id/*)
CREATE POLICY "Staff Manage Own Docs" ON storage.objects
FOR ALL USING (
    bucket_id = 'staff_documents'
    AND EXISTS (SELECT 1 FROM staff WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
);

-- 7. ANNOUNCEMENTS
CREATE POLICY "Read Announcements" ON storage.objects
FOR SELECT USING (bucket_id = 'announcements' AND auth.role() = 'authenticated');

-- 8. FEES RECEIPTS (Path: student_id/*)
CREATE POLICY "View Own Fees Receipts" ON storage.objects
FOR SELECT USING (
    bucket_id = 'fees_receipts'
    AND (
        EXISTS (SELECT 1 FROM students WHERE id::text = (storage.foldername(name))[1] AND user_id = auth.uid())
        OR
        can_view_student(auth.uid(), (storage.foldername(name))[1]::uuid)
    )
);

-- 9. TRANSPORT FILES
CREATE POLICY "Drivers Read Transport" ON storage.objects
FOR SELECT USING (
    bucket_id = 'transport_files'
    AND has_role(auth.uid(), 'Driver')
);

-- 10. HOSTEL DOCUMENTS
CREATE POLICY "Warden Manage Hostel Docs" ON storage.objects
FOR ALL USING (
    bucket_id = 'hostel_documents'
    AND has_role(auth.uid(), 'Warden')
);

-- ====================================================
-- 5. FUNCTIONS
-- ====================================================

-- 1. ROLE CHECK
CREATE OR REPLACE FUNCTION has_role(_user_id UUID, _role_name TEXT)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM user_roles ur
        JOIN roles r ON ur.role_id = r.id
        WHERE ur.user_id = _user_id AND r.name = _role_name
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. PERMISSION CHECK
CREATE OR REPLACE FUNCTION has_permission(_user_id UUID, _permission_name TEXT)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM user_roles ur
        JOIN role_permissions rp ON ur.role_id = rp.role_id
        JOIN permissions p ON rp.permission_id = p.id
        WHERE ur.user_id = _user_id AND p.name = _permission_name
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. SCHOOL ID FETCH
CREATE OR REPLACE FUNCTION get_school_id(_user_id UUID)
RETURNS UUID AS $$
DECLARE
    _school_id UUID;
BEGIN
    SELECT school_id INTO _school_id
    FROM user_roles
    WHERE user_id = _user_id
    LIMIT 1;
    
    RETURN _school_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. STUDENT VIEW CHECK
CREATE OR REPLACE FUNCTION can_view_student(_user_id UUID, _student_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    -- Check if user is parent of student
    IF EXISTS (
        SELECT 1 FROM student_parents sp
        JOIN parents p ON sp.parent_id = p.id
        WHERE p.user_id = _user_id AND sp.student_id = _student_id
    ) THEN
        RETURN TRUE;
    END IF;

    -- Check if user is teacher of student's class
    IF EXISTS (
        SELECT 1 FROM students s
        WHERE s.id = _student_id
        AND is_class_teacher(_user_id, s.class_id)
    ) THEN
        RETURN TRUE;
    END IF;

    -- Check if user is admin/principal
    IF has_role(_user_id, 'Principal') OR has_role(_user_id, 'School Admin') THEN
        RETURN TRUE;
    END IF;
    
    -- Check if user is the student themselves
    IF EXISTS (
        SELECT 1 FROM students WHERE id = _student_id AND user_id = _user_id
    ) THEN
        RETURN TRUE;
    END IF;

    RETURN FALSE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. STAFF VIEW CHECK
CREATE OR REPLACE FUNCTION can_view_staff(_user_id UUID, _staff_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    -- Check if user is the staff member
    IF EXISTS (
        SELECT 1 FROM staff WHERE id = _staff_id AND user_id = _user_id
    ) THEN
        RETURN TRUE;
    END IF;

    -- Check if user is HR/Admin/Principal
    IF has_role(_user_id, 'HR Manager') OR 
       has_role(_user_id, 'Principal') OR 
       has_role(_user_id, 'School Admin') THEN
        RETURN TRUE;
    END IF;

    RETURN FALSE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. CLASS TEACHER CHECK
CREATE OR REPLACE FUNCTION is_class_teacher(_user_id UUID, _class_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    -- Assuming teachers table links to users and classes might have a teacher assigned, 
    -- OR we check if the teacher teaches any subject in that class.
    -- For simplicity based on schema:
    -- We need to check if the user is a teacher.
    -- And if that teacher is associated with the class (e.g. via timetable or direct assignment if added later).
    -- For now, let's assume a simple check if they are a teacher in the same school, 
    -- but ideally this should be more specific. 
    -- Refined logic: Check if user is a teacher.
    
    -- NOTE: The schema for `classes` doesn't have a `teacher_id` (class teacher).
    -- `timetable_slots` links teachers to classes.
    -- `subjects` doesn't link to classes directly (many-to-many usually).
    
    -- Let's assume for this template: 
    -- 1. User is a teacher.
    -- 2. Teacher teaches at least one slot in this class OR is the form tutor (if we had that field).
    
    -- For this skeleton, we will return TRUE if they are a teacher in the same school as the class
    -- AND they have at least one timetable slot for this class.
    
    RETURN EXISTS (
        SELECT 1 FROM teachers t
        JOIN timetable_slots ts ON t.id = ts.teacher_id
        JOIN timetables tt ON ts.timetable_id = tt.id
        WHERE t.user_id = _user_id AND tt.class_id = _class_id
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 7. ATTENDANCE PERMISSION
CREATE OR REPLACE FUNCTION can_edit_attendance(_user_id UUID, _class_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    IF has_role(_user_id, 'Principal') OR has_role(_user_id, 'School Admin') THEN
        RETURN TRUE;
    END IF;

    RETURN is_class_teacher(_user_id, _class_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 8. MARKS PERMISSION
CREATE OR REPLACE FUNCTION can_edit_marks(_user_id UUID, _class_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    IF has_role(_user_id, 'Principal') OR has_role(_user_id, 'School Admin') THEN
        RETURN TRUE;
    END IF;

    RETURN is_class_teacher(_user_id, _class_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 9. ASSIGNMENT SUBMISSION PERMISSION
CREATE OR REPLACE FUNCTION can_submit_assignment(_user_id UUID, _assignment_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    _student_class_id UUID;
    _assignment_class_id UUID;
BEGIN
    -- Get student's class
    SELECT class_id INTO _student_class_id
    FROM students
    WHERE user_id = _user_id;

    -- Get assignment's class
    SELECT class_id INTO _assignment_class_id
    FROM assignments
    WHERE id = _assignment_id;

    RETURN _student_class_id = _assignment_class_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 10. TIMESTAMP HELPER
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 11. STUB FUNCTIONS
CREATE OR REPLACE FUNCTION can_view_bus_route(_user_id UUID, _route_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN TRUE; -- Placeholder
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION can_manage_task(_user_id UUID, _task_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN TRUE; -- Placeholder
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION can_view_document(_user_id UUID, _document_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN TRUE; -- Placeholder
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ====================================================
-- 6. TRIGGERS
-- ====================================================

-- Helper table for audit (created here to support the trigger)
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name TEXT,
    record_id UUID,
    user_id UUID,
    action TEXT,
    old_data JSONB,
    new_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Helper columns for specific triggers
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS status_changed_at TIMESTAMP WITH TIME ZONE;
ALTER TABLE incident_reports ADD COLUMN IF NOT EXISTS last_updated_at TIMESTAMP WITH TIME ZONE;

-- Trigger Functions (defined here as they are specific to these triggers)

CREATE OR REPLACE FUNCTION audit_attendance_insert()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_logs (table_name, record_id, user_id, action, new_data)
    VALUES ('attendance', NEW.id, auth.uid(), 'INSERT', row_to_json(NEW));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION task_status_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status IS DISTINCT FROM OLD.status THEN
        NEW.status_changed_at = NOW();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION incident_report_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.last_updated_at = NOW();
    NEW.updated_at = NOW(); -- Also update standard field
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 1. UPDATED_AT TRIGGERS
DO $$
DECLARE
    t text;
BEGIN
    FOR t IN SELECT unnest(ARRAY[
        'users', 'students', 'parents', 'teachers', 'staff', 'classes', 'subjects',
        'assignments', 'submissions', 'attendance', 'exams', 'exam_schedules', 'results',
        'fee_structures', 'invoices', 'transactions', 'shift_assignments', 'staff_attendance',
        'tasks', 'incident_reports', 'vehicles', 'bus_routes', 'bus_stops', 'bus_assignments',
        'bus_stop_students', 'bus_route_logs', 'hostel_rooms', 'hostel_assignments',
        'hostel_attendance', 'documents'
    ]) LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_' || t || '_timestamp') THEN
            EXECUTE format('CREATE TRIGGER update_%I_timestamp BEFORE UPDATE ON %I FOR EACH ROW EXECUTE FUNCTION update_timestamp()', t, t);
        END IF;
    END LOOP;
END $$;

-- 2. ATTENDANCE AUDIT TRIGGER
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'audit_attendance_insert_trigger') THEN
    CREATE TRIGGER audit_attendance_insert_trigger
    AFTER INSERT ON attendance
    FOR EACH ROW
    EXECUTE FUNCTION audit_attendance_insert();
  END IF;
END $$;

-- 3. TASK STATUS TIMESTAMP TRIGGER
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'task_status_update_trigger') THEN
    CREATE TRIGGER task_status_update_trigger
    BEFORE UPDATE ON tasks
    FOR EACH ROW
    EXECUTE FUNCTION task_status_timestamp();
  END IF;
END $$;

-- 4. INCIDENT REPORT TIMESTAMP
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'incident_report_update_trigger') THEN
    CREATE TRIGGER incident_report_update_trigger
    BEFORE UPDATE ON incident_reports
    FOR EACH ROW
    EXECUTE FUNCTION incident_report_timestamp();
  END IF;
END $$;

-- 5. OPTIONAL STUB TRIGGERS
CREATE OR REPLACE FUNCTION stub_trigger_func() RETURNS TRIGGER AS $$ BEGIN RETURN NEW; END; $$ LANGUAGE plpgsql;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'validate_exam_schedule_trigger') THEN
    CREATE TRIGGER validate_exam_schedule_trigger
    BEFORE UPDATE ON exam_schedules
    FOR EACH ROW
    EXECUTE FUNCTION stub_trigger_func();
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'log_bus_route_insert_trigger') THEN
    CREATE TRIGGER log_bus_route_insert_trigger
    BEFORE INSERT ON bus_route_logs
    FOR EACH ROW
    EXECUTE FUNCTION stub_trigger_func();
  END IF;
END $$;

-- ====================================================
-- 7. INDEXES
-- ====================================================

-- 1. USERS & ROLES
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_full_name_gin ON users USING GIN (to_tsvector('english', full_name));
CREATE INDEX IF NOT EXISTS idx_roles_school_id ON roles(school_id);
CREATE INDEX IF NOT EXISTS idx_roles_name ON roles(name);
CREATE INDEX IF NOT EXISTS idx_permissions_name ON permissions(name);
CREATE INDEX IF NOT EXISTS idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX IF NOT EXISTS idx_role_permissions_permission_id ON role_permissions(permission_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_school_id ON user_roles(school_id);

-- 2. SCHOOL METADATA
CREATE INDEX IF NOT EXISTS idx_schools_meta_name ON schools_meta(name);

-- 3. ACADEMIC TABLES
CREATE INDEX IF NOT EXISTS idx_classes_school_id ON classes(school_id);
CREATE INDEX IF NOT EXISTS idx_students_school_id ON students(school_id);
CREATE INDEX IF NOT EXISTS idx_students_class_id ON students(class_id);
CREATE INDEX IF NOT EXISTS idx_students_user_id ON students(user_id);
CREATE INDEX IF NOT EXISTS idx_students_full_name_gin ON students USING GIN (to_tsvector('english', first_name || ' ' || last_name));
CREATE INDEX IF NOT EXISTS idx_parents_school_id ON parents(school_id);
CREATE INDEX IF NOT EXISTS idx_parents_user_id ON parents(user_id);
CREATE INDEX IF NOT EXISTS idx_student_parents_student_id ON student_parents(student_id);
CREATE INDEX IF NOT EXISTS idx_student_parents_parent_id ON student_parents(parent_id);
CREATE INDEX IF NOT EXISTS idx_teachers_school_id ON teachers(school_id);
CREATE INDEX IF NOT EXISTS idx_teachers_user_id ON teachers(user_id);
CREATE INDEX IF NOT EXISTS idx_teachers_full_name_gin ON teachers USING GIN (to_tsvector('english', first_name || ' ' || last_name));
CREATE INDEX IF NOT EXISTS idx_subjects_school_id ON subjects(school_id);

-- 4. ATTENDANCE & TIMETABLE
CREATE INDEX IF NOT EXISTS idx_attendance_school_id ON attendance(school_id);
CREATE INDEX IF NOT EXISTS idx_attendance_student_id ON attendance(student_id);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(date);
CREATE INDEX IF NOT EXISTS idx_timetables_school_id ON timetables(school_id);
CREATE INDEX IF NOT EXISTS idx_timetables_class_id ON timetables(class_id);
CREATE INDEX IF NOT EXISTS idx_timetable_slots_timetable_id ON timetable_slots(timetable_id);
CREATE INDEX IF NOT EXISTS idx_timetable_slots_teacher_id ON timetable_slots(teacher_id);
CREATE INDEX IF NOT EXISTS idx_timetable_slots_subject_id ON timetable_slots(subject_id);

-- 5. ASSIGNMENTS & SUBMISSIONS
CREATE INDEX IF NOT EXISTS idx_assignments_school_id ON assignments(school_id);
CREATE INDEX IF NOT EXISTS idx_assignments_class_id ON assignments(class_id);
CREATE INDEX IF NOT EXISTS idx_assignments_subject_id ON assignments(subject_id);
CREATE INDEX IF NOT EXISTS idx_assignments_teacher_id ON assignments(teacher_id);
CREATE INDEX IF NOT EXISTS idx_submissions_assignment_id ON submissions(assignment_id);
CREATE INDEX IF NOT EXISTS idx_submissions_student_id ON submissions(student_id);

-- 6. EXAMS & RESULTS
CREATE INDEX IF NOT EXISTS idx_exams_school_id ON exams(school_id);
CREATE INDEX IF NOT EXISTS idx_exam_schedules_exam_id ON exam_schedules(exam_id);
CREATE INDEX IF NOT EXISTS idx_exam_schedules_class_id ON exam_schedules(class_id);
CREATE INDEX IF NOT EXISTS idx_results_exam_id ON results(exam_id);
CREATE INDEX IF NOT EXISTS idx_results_student_id ON results(student_id);
CREATE INDEX IF NOT EXISTS idx_results_subject_id ON results(subject_id);

-- 7. FEES & FINANCE
CREATE INDEX IF NOT EXISTS idx_fee_structures_school_id ON fee_structures(school_id);
CREATE INDEX IF NOT EXISTS idx_fee_structures_class_id ON fee_structures(class_id);
CREATE INDEX IF NOT EXISTS idx_invoices_school_id ON invoices(school_id);
CREATE INDEX IF NOT EXISTS idx_invoices_student_id ON invoices(student_id);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_transactions_school_id ON transactions(school_id);
CREATE INDEX IF NOT EXISTS idx_transactions_invoice_id ON transactions(invoice_id);

-- 8. SUPPORT STAFF & OPERATIONS
CREATE INDEX IF NOT EXISTS idx_staff_school_id ON staff(school_id);
CREATE INDEX IF NOT EXISTS idx_staff_user_id ON staff(user_id);
CREATE INDEX IF NOT EXISTS idx_staff_full_name_gin ON staff USING GIN (to_tsvector('english', first_name || ' ' || last_name));
CREATE INDEX IF NOT EXISTS idx_staff_roles_staff_id ON staff_roles(staff_id);
CREATE INDEX IF NOT EXISTS idx_shift_assignments_staff_id ON shift_assignments(staff_id);
CREATE INDEX IF NOT EXISTS idx_staff_attendance_staff_id ON staff_attendance(staff_id);
CREATE INDEX IF NOT EXISTS idx_staff_attendance_date ON staff_attendance(date);
CREATE INDEX IF NOT EXISTS idx_tasks_school_id ON tasks(school_id);
CREATE INDEX IF NOT EXISTS idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX IF NOT EXISTS idx_tasks_status ON tasks(status);
CREATE INDEX IF NOT EXISTS idx_tasks_description_gin ON tasks USING GIN (to_tsvector('english', description));
CREATE INDEX IF NOT EXISTS idx_incident_reports_school_id ON incident_reports(school_id);
CREATE INDEX IF NOT EXISTS idx_incident_reports_reporter_id ON incident_reports(reporter_id);
CREATE INDEX IF NOT EXISTS idx_incident_reports_student_id ON incident_reports(student_id);
CREATE INDEX IF NOT EXISTS idx_incident_reports_description_gin ON incident_reports USING GIN (to_tsvector('english', description));

-- 9. TRANSPORT
CREATE INDEX IF NOT EXISTS idx_vehicles_school_id ON vehicles(school_id);
CREATE INDEX IF NOT EXISTS idx_bus_routes_school_id ON bus_routes(school_id);
CREATE INDEX IF NOT EXISTS idx_bus_stops_route_id ON bus_stops(route_id);
CREATE INDEX IF NOT EXISTS idx_bus_assignments_route_id ON bus_assignments(route_id);
CREATE INDEX IF NOT EXISTS idx_bus_assignments_driver_id ON bus_assignments(driver_id);
CREATE INDEX IF NOT EXISTS idx_bus_stop_students_stop_id ON bus_stop_students(stop_id);
CREATE INDEX IF NOT EXISTS idx_bus_stop_students_student_id ON bus_stop_students(student_id);
CREATE INDEX IF NOT EXISTS idx_bus_route_logs_route_id ON bus_route_logs(route_id);
CREATE INDEX IF NOT EXISTS idx_bus_route_logs_driver_id ON bus_route_logs(driver_id);
CREATE INDEX IF NOT EXISTS idx_bus_route_logs_date ON bus_route_logs(date);

-- 10. HOSTEL
CREATE INDEX IF NOT EXISTS idx_hostel_rooms_school_id ON hostel_rooms(school_id);
CREATE INDEX IF NOT EXISTS idx_hostel_assignments_student_id ON hostel_assignments(student_id);
CREATE INDEX IF NOT EXISTS idx_hostel_assignments_room_id ON hostel_assignments(room_id);
CREATE INDEX IF NOT EXISTS idx_hostel_attendance_student_id ON hostel_attendance(student_id);
CREATE INDEX IF NOT EXISTS idx_hostel_attendance_date ON hostel_attendance(date);

-- 11. DOCUMENTS
CREATE INDEX IF NOT EXISTS idx_documents_school_id ON documents(school_id);
CREATE INDEX IF NOT EXISTS idx_documents_uploader_id ON documents(uploader_id);
CREATE INDEX IF NOT EXISTS idx_documents_related_id ON documents(related_id);

-- ====================================================
-- 8. ROW LEVEL SECURITY (RLS)
-- ====================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE schools_meta ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE parents ENABLE ROW LEVEL SECURITY;
ALTER TABLE student_parents ENABLE ROW LEVEL SECURITY;
ALTER TABLE teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE timetables ENABLE ROW LEVEL SECURITY;
ALTER TABLE timetable_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE exam_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE results ENABLE ROW LEVEL SECURITY;
ALTER TABLE fee_structures ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE shift_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE incident_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE bus_routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE bus_stops ENABLE ROW LEVEL SECURITY;
ALTER TABLE bus_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE bus_stop_students ENABLE ROW LEVEL SECURITY;
ALTER TABLE bus_route_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE hostel_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE hostel_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE hostel_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;

-- 1. USERS
CREATE POLICY "Users can read own record" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Admins can read all users" ON users
    FOR SELECT USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin') OR 
        has_role(auth.uid(), 'HR Manager')
    );

-- 2. ROLES & PERMISSIONS
CREATE POLICY "Read only for admins" ON roles
    FOR SELECT USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Read only for admins" ON permissions
    FOR SELECT USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Read only for admins" ON role_permissions
    FOR SELECT USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

-- 3. USER_ROLES
CREATE POLICY "Admins can manage roles" ON user_roles
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Users can read own roles" ON user_roles
    FOR SELECT USING (auth.uid() = user_id);

-- 4. STUDENTS
CREATE POLICY "Parents can view own children" ON students
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM student_parents sp
            JOIN parents p ON sp.parent_id = p.id
            WHERE p.user_id = auth.uid() AND sp.student_id = students.id
        )
    );

CREATE POLICY "Teachers can view assigned classes" ON students
    FOR SELECT USING (
        is_class_teacher(auth.uid(), class_id)
    );

CREATE POLICY "Admins have full access" ON students
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Students can view self" ON students
    FOR SELECT USING (user_id = auth.uid());

-- 5. PARENTS
CREATE POLICY "Admins and linked parents can view" ON parents
    FOR SELECT USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin') OR
        user_id = auth.uid()
    );

-- 6. TEACHERS
CREATE POLICY "Teachers can view self" ON teachers
    FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Admins can manage teachers" ON teachers
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

-- 7. CLASSES & SUBJECTS
CREATE POLICY "Teachers view assigned classes" ON classes
    FOR SELECT USING (
        is_class_teacher(auth.uid(), id) OR
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Admins manage classes" ON classes
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Admins manage subjects" ON subjects
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

-- 8. ATTENDANCE
CREATE POLICY "Teachers manage attendance" ON attendance
    FOR ALL USING (
        is_class_teacher(auth.uid(), (SELECT class_id FROM students WHERE id = attendance.student_id))
    );

CREATE POLICY "Parents view child attendance" ON attendance
    FOR SELECT USING (
        can_view_student(auth.uid(), student_id)
    );

CREATE POLICY "Admins manage attendance" ON attendance
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

-- 9. ASSIGNMENTS & SUBMISSIONS
CREATE POLICY "Teachers manage assignments" ON assignments
    FOR ALL USING (
        is_class_teacher(auth.uid(), class_id)
    );

CREATE POLICY "Students view assignments" ON assignments
    FOR SELECT USING (
        (SELECT class_id FROM students WHERE user_id = auth.uid()) = class_id
    );

CREATE POLICY "Students manage own submissions" ON submissions
    FOR ALL USING (
        (SELECT user_id FROM students WHERE id = student_id) = auth.uid()
    );

CREATE POLICY "Teachers view submissions" ON submissions
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM assignments a
            WHERE a.id = submissions.assignment_id
            AND is_class_teacher(auth.uid(), a.class_id)
        )
    );

-- 10. EXAMS & RESULTS
CREATE POLICY "Teachers manage results" ON results
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM subjects s
            WHERE s.id = results.subject_id
            -- Assuming teacher subject mapping logic exists or is simplified here
            -- For now, allowing teachers to manage results if they are staff
            AND has_role(auth.uid(), 'Teacher') 
        )
    );

CREATE POLICY "Students/Parents view results" ON results
    FOR SELECT USING (
        can_view_student(auth.uid(), student_id)
    );

CREATE POLICY "Admins manage exams" ON exams
    FOR ALL USING (
        has_role(auth.uid(), 'Principal') OR 
        has_role(auth.uid(), 'School Admin')
    );

-- 11. FEES
CREATE POLICY "Finance manage fees" ON invoices
    FOR ALL USING (
        has_role(auth.uid(), 'Finance Officer') OR
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Parents view invoices" ON invoices
    FOR SELECT USING (
        can_view_student(auth.uid(), student_id)
    );

-- 12. STAFF & OPERATIONS
CREATE POLICY "Staff view self" ON staff
    FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Admins manage staff" ON staff
    FOR ALL USING (
        has_role(auth.uid(), 'HR Manager') OR
        has_role(auth.uid(), 'Principal') OR
        has_role(auth.uid(), 'School Admin')
    );

CREATE POLICY "Staff view own shifts" ON shift_assignments
    FOR SELECT USING (
        (SELECT user_id FROM staff WHERE id = staff_id) = auth.uid()
    );

-- 13. TASKS
CREATE POLICY "Staff update own tasks" ON tasks
    FOR UPDATE USING (
        (SELECT user_id FROM staff WHERE id = assigned_to) = auth.uid()
    );

CREATE POLICY "Admins manage tasks" ON tasks
    FOR ALL USING (
        has_role(auth.uid(), 'School Admin') OR
        has_role(auth.uid(), 'Principal')
    );

-- 14. INCIDENT REPORTS
CREATE POLICY "Reporter manage own" ON incident_reports
    FOR ALL USING (reporter_id = auth.uid());

CREATE POLICY "Admins manage reports" ON incident_reports
    FOR ALL USING (
        has_role(auth.uid(), 'HR Manager') OR
        has_role(auth.uid(), 'School Admin')
    );

-- 15. TRANSPORT
CREATE POLICY "Drivers view routes" ON bus_routes
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM bus_assignments ba
            JOIN staff s ON ba.driver_id = s.id
            WHERE s.user_id = auth.uid() AND ba.route_id = bus_routes.id
        )
    );

CREATE POLICY "Admins manage transport" ON vehicles
    FOR ALL USING (
        has_role(auth.uid(), 'School Admin') OR
        has_role(auth.uid(), 'Principal')
    );

-- 16. HOSTEL
CREATE POLICY "Wardens manage hostel" ON hostel_rooms
    FOR ALL USING (
        has_role(auth.uid(), 'Warden') OR
        has_role(auth.uid(), 'School Admin')
    );

-- 17. DOCUMENTS
CREATE POLICY "View own documents" ON documents
    FOR SELECT USING (
        uploader_id = auth.uid() OR
        (related_to = 'student' AND can_view_student(auth.uid(), related_id))
    );

-- ====================================================
-- 9. SEED DATA (MINIMAL)
-- ====================================================

-- 1. DEFAULT ROLES
INSERT INTO roles (name, description) VALUES
('Super Admin', 'Platform superuser'),
('Principal', 'School head with full access'),
('School Admin', 'Administrative staff with high privileges'),
('Finance Officer', 'Manages fees and transactions'),
('HR Manager', 'Manages staff and payroll'),
('Academic Coordinator', 'Oversees academic activities'),
('Head Teacher', 'Senior teacher role'),
('Teacher', 'Academic staff'),
('Parent', 'Guardian of student'),
('Student', 'Learner'),
('Support Staff', 'General support role'),
('Driver', 'Transport staff'),
('Warden', 'Hostel staff')
ON CONFLICT DO NOTHING;

-- 2. PERMISSIONS
-- Insert basic permissions (idempotent)
DO $$
DECLARE
    r text;
    a text;
BEGIN
    FOREACH r IN ARRAY ARRAY[
        'users', 'students', 'teachers', 'staff', 'classes', 'subjects',
        'attendance', 'assignments', 'submissions', 'exams', 'results',
        'fee_structures', 'invoices', 'transactions', 'announcements',
        'vehicles', 'bus_routes', 'bus_stops', 'bus_assignments', 'tasks',
        'incident_reports', 'documents', 'hostel_rooms'
    ] LOOP
        FOREACH a IN ARRAY ARRAY['read', 'create', 'update', 'delete'] LOOP
            INSERT INTO permissions (name, description)
            VALUES (r || '.' || a, 'Permission to ' || a || ' ' || r)
            ON CONFLICT (name) DO NOTHING;
        END LOOP;
    END LOOP;
    
    -- Add specific extra permissions
    INSERT INTO permissions (name, description) VALUES
    ('submissions.grade', 'Permission to grade submissions'),
    ('attendance.approve', 'Permission to approve attendance'),
    ('tasks.assign', 'Permission to assign tasks'),
    ('documents.upload', 'Permission to upload documents')
    ON CONFLICT (name) DO NOTHING;
END $$;

-- 3. ROLE PERMISSIONS (BUNDLES)
-- Helper function to assign permission to role
CREATE OR REPLACE FUNCTION assign_perm(_role_name TEXT, _perm_name TEXT)
RETURNS VOID AS $$
DECLARE
    _r_id UUID;
    _p_id UUID;
BEGIN
    SELECT id INTO _r_id FROM roles WHERE name = _role_name;
    SELECT id INTO _p_id FROM permissions WHERE name = _perm_name;
    
    IF _r_id IS NOT NULL AND _p_id IS NOT NULL THEN
        INSERT INTO role_permissions (role_id, permission_id)
        VALUES (_r_id, _p_id)
        ON CONFLICT DO NOTHING;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Principal Bundle (All permissions)
DO $$
DECLARE
    p record;
BEGIN
    FOR p IN SELECT name FROM permissions LOOP
        PERFORM assign_perm('Principal', p.name);
    END LOOP;
END $$;

-- School Admin Bundle
DO $$
DECLARE
    perms text[] := ARRAY[
        'students.read', 'students.create', 'students.update', 'students.delete',
        'teachers.read', 'teachers.create', 'teachers.update', 'teachers.delete',
        'classes.read', 'classes.create', 'classes.update', 'classes.delete',
        'subjects.read', 'subjects.create', 'subjects.update', 'subjects.delete',
        'attendance.read', 'attendance.create', 'attendance.update',
        'announcements.read', 'announcements.create', 'announcements.update', 'announcements.delete',
        'fee_structures.read', 'invoices.read', 'transactions.read',
        'results.read'
    ];
    p text;
BEGIN
    FOREACH p IN ARRAY perms LOOP
        PERFORM assign_perm('School Admin', p);
    END LOOP;
END $$;

-- Teacher Bundle
DO $$
DECLARE
    perms text[] := ARRAY[
        'students.read',
        'assignments.read', 'assignments.create', 'assignments.update',
        'submissions.read', 'submissions.grade',
        'attendance.read', 'attendance.create', 'attendance.update',
        'announcements.read',
        'results.read', 'results.create', 'results.update'
    ];
    p text;
BEGIN
    FOREACH p IN ARRAY perms LOOP
        PERFORM assign_perm('Teacher', p);
    END LOOP;
END $$;

-- Parent Bundle
DO $$
DECLARE
    perms text[] := ARRAY[
        'students.read',
        'announcements.read',
        'attendance.read',
        'results.read',
        'invoices.read',
        'transactions.create' -- Pay invoice
    ];
    p text;
BEGIN
    FOREACH p IN ARRAY perms LOOP
        PERFORM assign_perm('Parent', p);
    END LOOP;
END $$;

-- Student Bundle
DO $$
DECLARE
    perms text[] := ARRAY[
        'students.read',
        'assignments.read',
        'submissions.create', 'submissions.read', 'submissions.update',
        'announcements.read',
        'results.read'
    ];
    p text;
BEGIN
    FOREACH p IN ARRAY perms LOOP
        PERFORM assign_perm('Student', p);
    END LOOP;
END $$;

-- Support Staff Bundle
DO $$
DECLARE
    perms text[] := ARRAY[
        'tasks.read', 'tasks.update'
    ];
    p text;
BEGIN
    FOREACH p IN ARRAY perms LOOP
        PERFORM assign_perm('Support Staff', p);
    END LOOP;
END $$;

-- Drop helper function
DROP FUNCTION assign_perm;

-- 4. OPTIONAL SEEDS
-- Placeholder Admin User (Service Role)
INSERT INTO users (id, email, full_name)
VALUES ('00000000-0000-0000-0000-000000000001', 'admin@placeholder.com', 'System Admin')
ON CONFLICT (id) DO NOTHING;

-- Assign School Admin role to placeholder user
INSERT INTO user_roles (user_id, role_id)
SELECT '00000000-0000-0000-0000-000000000001', id FROM roles WHERE name = 'School Admin'
ON CONFLICT DO NOTHING;

-- ====================================================
-- END OF FILE
-- ====================================================
