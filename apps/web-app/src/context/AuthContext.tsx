import React, { createContext, useContext, useState, useEffect } from 'react'

interface AuthContextType {
    user: any | null
    loading: boolean
    signIn: () => Promise<void>
    signOut: () => Promise<void>
}

const AuthContext = createContext<AuthContextType | undefined>(undefined)

export function AuthProvider({ children }: { children: React.ReactNode }) {
    const [user, setUser] = useState<any | null>(null)
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        // Check active session
        // Placeholder logic
        setUser(null)
        setLoading(false)
    }, [])

    const signIn = async () => {
        // Implement sign in logic
    }

    const signOut = async () => {
        // Implement sign out logic
        setUser(null)
    }

    return (
        <AuthContext.Provider value={{ user, loading, signIn, signOut }}>
            {children}
        </AuthContext.Provider>
    )
}

export function useAuth() {
    const context = useContext(AuthContext)
    if (context === undefined) {
        throw new Error('useAuth must be used within an AuthProvider')
    }
    return context
}
