const { spawn } = require('child_process');

function addEnv(name, value) {
  return new Promise((resolve, reject) => {
    const child = spawn('cmd.exe', ['/c', 'npx.cmd vercel env add ' + name + ' production --token Bge0nCtIx1WnyJyUk0SV4yem --scope lucas-projects-a375f211'], { stdio: ['pipe', process.stdout, process.stderr] });
    child.stdin.write(value);
    child.stdin.end();
    child.on('close', code => {
      if (code === 0) resolve();
      else reject(new Error('Failed ' + name));
    });
  });
}

function rmEnv(name) {
  return new Promise((resolve) => {
    const child = spawn('cmd.exe', ['/c', 'npx.cmd vercel env rm ' + name + ' production --token Bge0nCtIx1WnyJyUk0SV4yem --scope lucas-projects-a375f211 --yes'], { stdio: 'inherit' });
    child.on('close', () => resolve());
  });
}

async function run() {
  await rmEnv('DATABASE_URL');
  await rmEnv('JWT_SECRET');
  await rmEnv('YOUTUBE_API_KEY');

  await addEnv('DATABASE_URL', 'postgres://postgres:km3nWyqka6tb1HloQdxJFp8ahIkkdPyRS0CN4gje6XSFAaSAdGlgO3hvOk4t2DQI@187.77.230.251:5437/postgres?sslmode=disable');
  await addEnv('JWT_SECRET', 'jovem_concurseiro_secret_key_2026');
  await addEnv('YOUTUBE_API_KEY', 'AIzaSyDD0hcuPTAAqXyKIjGGHveaDDDB6iEc95M');
  console.log('Done!');
}
run();
