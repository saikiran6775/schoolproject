import React, { createContext, useContext, useState, useEffect } from 'react'

interface InstanceContextType {
    instanceId: string | null
    loading: boolean
}

const InstanceContext = createContext<InstanceContextType | undefined>(undefined)

export function InstanceProvider({ children }: { children: React.ReactNode }) {
    const [instanceId, setInstanceId] = useState<string | null>(null)
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        // Detect instance from subdomain or config
        // Placeholder logic
        const id = 'default-instance'
        setInstanceId(id)
        setLoading(false)
    }, [])

    return (
        <InstanceContext.Provider value={{ instanceId, loading }}>
            {children}
        </InstanceContext.Provider>
    )
}

export function useInstance() {
    const context = useContext(InstanceContext)
    if (context === undefined) {
        throw new Error('useInstance must be used within an InstanceProvider')
    }
    return context
}
