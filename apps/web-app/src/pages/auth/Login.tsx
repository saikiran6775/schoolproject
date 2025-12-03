import { Button } from "@/components/ui/Button"
import { useAuth } from "@/context/AuthContext"

export default function Login() {
    const { signIn } = useAuth()

    return (
        <div className="flex h-screen items-center justify-center">
            <div className="w-full max-w-md space-y-8">
                <div className="text-center">
                    <h2 className="mt-6 text-3xl font-bold tracking-tight">
                        Sign in to your account
                    </h2>
                </div>
                <div className="mt-8 space-y-6">
                    <Button className="w-full" onClick={signIn}>
                        Sign In
                    </Button>
                </div>
            </div>
        </div>
    )
}
